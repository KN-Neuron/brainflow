#include "halo_udp.h"

#include <math.h>
#include <string.h>

#include "timestamp.h"

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#else
#include <netdb.h>
#endif


// Wire format, little-endian. Must match ads_pkt_t / tlm_pkt_t in the ads1299_halo firmware.
//   HELO: magic, flags u8 (bit0 = impedance mode), gain u8
//   WGET: magic -> WCUR (used only as a presence probe)
//   EADS: magic, seq u32, first_sample u32, n_samples u16, sample_bytes u16, then n frames of
//         3 status bytes + 4 x int24 big-endian
//   HTLM: magic, seq u32, soc u16, mV u16, gauge flags u16, accel x/y/z i16, then (newer firmware)
//         mA i16, health u8, health status u8, then gain u8, mode u8
#define HALO_MAGIC_HELO 0x4F4C4548u
#define HALO_MAGIC_WGET 0x54454757u
#define HALO_MAGIC_WCUR 0x52554357u
#define HALO_MAGIC_EADS 0x53444145u
#define HALO_MAGIC_HTLM 0x4D4C5448u

#define HALO_HELLO_FLAG_IMPEDANCE 0x01

#define HALO_NUM_CHANNELS 4
#define HALO_STATUS_BYTES 3
#define HALO_SAMPLE_BYTES (HALO_STATUS_BYTES + 3 * HALO_NUM_CHANNELS)
#define HALO_EADS_HEADER_BYTES 16
#define HALO_HTLM_BASE_BYTES 20
#define HALO_HTLM_EXT_BYTES 24
#define HALO_HTLM_MODE_BYTES 26

#define HALO_VREF 4.5
#define HALO_ACCEL_LSB_PER_G 256.0
#define HALO_DEFAULT_GAIN 24

// Re-sent this often so the stream resumes after the headset reboots (it forgets its client).
#define HALO_HELLO_INTERVAL_S 1.0
// Without gain telemetry for this long, scale EEG with the requested gain instead.
#define HALO_GAIN_WAIT_S 2.0
// A larger backward step in the sample counter means the headset restarted, not a reordered
// datagram (same threshold as plot.py).
#define HALO_RESYNC_SAMPLES 500
// The timestamp model tracks the minimum observed latency. Let it rise this fast (s per s) so it
// follows a headset clock that runs slower than the host clock.
#define HALO_CLOCK_DRIFT_ALLOWANCE 5e-4


static inline uint16_t read_u16 (const unsigned char *p)
{
    return (uint16_t)(p[0] | (p[1] << 8));
}

static inline uint32_t read_u32 (const unsigned char *p)
{
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static inline int16_t read_i16 (const unsigned char *p)
{
    return (int16_t)read_u16 (p);
}


HaloUDP::HaloUDP (struct BrainFlowInputParams params)
    : Board ((int)BoardIds::HALO_UDP_BOARD, params)
{
    keep_alive = false;
    initialized = false;
    device_port = default_port;
    socket = NULL;
    requested_gain = HALO_DEFAULT_GAIN;
    impedance_mode = false;
    hello_pending = false;
    applied_gain = -1;
    have_expected_sample = false;
    expected_sample = 0;
    have_time_offset = false;
    time_offset = 0.0;
    last_offset_update = 0.0;
    stream_start_time = 0.0;
    gain_warning_shown = false;
}

HaloUDP::~HaloUDP ()
{
    skip_logs = true;
    release_session ();
}

bool HaloUDP::is_valid_gain (int gain)
{
    return (gain == 1) || (gain == 2) || (gain == 4) || (gain == 6) || (gain == 8) ||
        (gain == 12) || (gain == 24);
}

int HaloUDP::resolve_ipv4 (const std::string &host, std::string &ip)
{
#ifdef _WIN32
    WSADATA wsadata;
    if (WSAStartup (MAKEWORD (2, 2), &wsadata) != 0)
    {
        return (int)BrainFlowExitCodes::GENERAL_ERROR;
    }
#endif
    int res = (int)BrainFlowExitCodes::INVALID_ARGUMENTS_ERROR;
    struct addrinfo hints;
    memset (&hints, 0, sizeof (hints));
    hints.ai_family = AF_INET;
    hints.ai_socktype = SOCK_DGRAM;
    struct addrinfo *result = NULL;
    // getaddrinfo also resolves "halo.local" through the system mDNS resolver (nss-mdns on
    // Linux, built in on macOS and Windows 10+).
    if ((getaddrinfo (host.c_str (), NULL, &hints, &result) == 0) && (result != NULL))
    {
        char buf[INET_ADDRSTRLEN];
        struct sockaddr_in *addr = (struct sockaddr_in *)result->ai_addr;
        if (inet_ntop (AF_INET, &addr->sin_addr, buf, sizeof (buf)) != NULL)
        {
            ip = buf;
            res = (int)BrainFlowExitCodes::STATUS_OK;
        }
    }
    if (result != NULL)
    {
        freeaddrinfo (result);
    }
#ifdef _WIN32
    WSACleanup ();
#endif
    return res;
}

int HaloUDP::open_socket (SocketClientUDP **sock)
{
    SocketClientUDP *s = new SocketClientUDP (device_ip.c_str (), device_port);
    int res = s->connect ();
    if (res != (int)SocketClientUDPReturnCodes::STATUS_OK)
    {
        safe_logger (spdlog::level::err, "failed to create socket for {}:{}, res {}", device_ip,
            device_port, res);
        delete s;
        return (int)BrainFlowExitCodes::GENERAL_ERROR;
    }
    // shortest allowed timeout, so the read loop can send keepalive hellos on time
    s->set_timeout (1);
    *sock = s;
    return (int)BrainFlowExitCodes::STATUS_OK;
}

int HaloUDP::send_hello (SocketClientUDP *sock)
{
    // Always the full form: a bare 4-byte hello would turn impedance mode off.
    unsigned char msg[6];
    uint32_t magic = HALO_MAGIC_HELO;
    memcpy (msg, &magic, 4);
    msg[4] = impedance_mode ? HALO_HELLO_FLAG_IMPEDANCE : 0;
    msg[5] = (unsigned char)requested_gain.load ();
    int res = sock->send ((const char *)msg, (int)sizeof (msg));
    if (res != (int)sizeof (msg))
    {
        safe_logger (spdlog::level::warn, "failed to send hello, res {}", res);
        return (int)BrainFlowExitCodes::BOARD_WRITE_ERROR;
    }
    return (int)BrainFlowExitCodes::STATUS_OK;
}

int HaloUDP::prepare_session ()
{
    if (initialized)
    {
        safe_logger (spdlog::level::info, "Session is already prepared");
        return (int)BrainFlowExitCodes::STATUS_OK;
    }
    if ((params.timeout < 1) || (params.timeout > 600))
    {
        params.timeout = 5;
    }
    std::string host = params.ip_address.empty () ? default_host : params.ip_address;
    device_port = (params.ip_port > 0) ? params.ip_port : default_port;
    if (resolve_ipv4 (host, device_ip) != (int)BrainFlowExitCodes::STATUS_OK)
    {
        safe_logger (spdlog::level::err,
            "can not resolve {}, set ip_address to the headset's IP address", host);
        return (int)BrainFlowExitCodes::INVALID_ARGUMENTS_ERROR;
    }
    safe_logger (spdlog::level::info, "Halo at {} ({}:{})", host, device_ip, device_port);

    // Probe with WGET: it gets a reply without redirecting the stream from another receiver.
    // The probe socket is closed afterwards; start_stream opens a fresh one.
    SocketClientUDP *probe = NULL;
    int res = open_socket (&probe);
    if (res != (int)BrainFlowExitCodes::STATUS_OK)
    {
        return res;
    }
    res = (int)BrainFlowExitCodes::BOARD_NOT_READY_ERROR;
    uint32_t wget = HALO_MAGIC_WGET;
    unsigned char buf[2048];
    double deadline = get_timestamp () + params.timeout;
    while ((res != (int)BrainFlowExitCodes::STATUS_OK) && (get_timestamp () < deadline))
    {
        probe->send ((const char *)&wget, 4);
        int len = probe->recv (buf, (int)sizeof (buf));
        if (len >= 4)
        {
            uint32_t magic = read_u32 (buf);
            if ((magic == HALO_MAGIC_WCUR) || (magic == HALO_MAGIC_EADS) ||
                (magic == HALO_MAGIC_HTLM))
            {
                res = (int)BrainFlowExitCodes::STATUS_OK;
            }
        }
    }
    probe->close ();
    delete probe;
    if (res != (int)BrainFlowExitCodes::STATUS_OK)
    {
        safe_logger (spdlog::level::err, "no answer from the Halo at {}:{} within {} s", device_ip,
            device_port, params.timeout);
        return res;
    }
    initialized = true;
    return (int)BrainFlowExitCodes::STATUS_OK;
}

int HaloUDP::start_stream (int buffer_size, const char *streamer_params)
{
    if (!initialized)
    {
        safe_logger (spdlog::level::err, "You need to call prepare_session before start_stream");
        return (int)BrainFlowExitCodes::BOARD_NOT_CREATED_ERROR;
    }
    if (keep_alive)
    {
        safe_logger (spdlog::level::err, "Streaming thread already running");
        return (int)BrainFlowExitCodes::STREAM_ALREADY_RUN_ERROR;
    }
    int res = prepare_for_acquisition (buffer_size, streamer_params);
    if (res != (int)BrainFlowExitCodes::STATUS_OK)
    {
        return res;
    }
    // A new socket (new local port) leaves behind anything the headset sent to an old one.
    res = open_socket (&socket);
    if (res != (int)BrainFlowExitCodes::STATUS_OK)
    {
        return res;
    }
    res = send_hello (socket);
    if (res != (int)BrainFlowExitCodes::STATUS_OK)
    {
        delete socket;
        socket = NULL;
        return res;
    }
    applied_gain = -1;
    have_expected_sample = false;
    have_time_offset = false;
    gain_warning_shown = false;
    stream_start_time = get_timestamp ();
    keep_alive = true;
    streaming_thread = std::thread ([this] { this->read_thread (); });
    return (int)BrainFlowExitCodes::STATUS_OK;
}

int HaloUDP::stop_stream ()
{
    if (!keep_alive)
    {
        return (int)BrainFlowExitCodes::STREAM_THREAD_IS_NOT_RUNNING;
    }
    keep_alive = false;
    streaming_thread.join ();
    // The firmware has no stop command: it keeps sending to this port until another host says
    // hello. Closing the socket is what ends the stream for us.
    if (socket != NULL)
    {
        socket->close ();
        delete socket;
        socket = NULL;
    }
    return (int)BrainFlowExitCodes::STATUS_OK;
}

int HaloUDP::release_session ()
{
    if (initialized)
    {
        if (keep_alive)
        {
            stop_stream ();
        }
        free_packages ();
        initialized = false;
    }
    return (int)BrainFlowExitCodes::STATUS_OK;
}

int HaloUDP::config_board (std::string config, std::string &response)
{
    if (!initialized)
    {
        safe_logger (spdlog::level::err, "You need to call prepare_session before config_board");
        return (int)BrainFlowExitCodes::BOARD_NOT_CREATED_ERROR;
    }
    if (config.rfind ("gain:", 0) == 0)
    {
        int gain = 0;
        try
        {
            size_t pos = 0;
            gain = std::stoi (config.substr (5), &pos);
            if (pos != config.size () - 5)
            {
                gain = 0;
            }
        }
        catch (...)
        {
            gain = 0;
        }
        if (!is_valid_gain (gain))
        {
            safe_logger (
                spdlog::level::err, "invalid gain in '{}', use 1, 2, 4, 6, 8, 12 or 24", config);
            return (int)BrainFlowExitCodes::INVALID_ARGUMENTS_ERROR;
        }
        requested_gain = gain;
        hello_pending = true;
        safe_logger (spdlog::level::info, "requested gain {}", gain);
        return (int)BrainFlowExitCodes::STATUS_OK;
    }
    if ((config == "impedance:on") || (config == "impedance:off"))
    {
        impedance_mode = (config == "impedance:on");
        hello_pending = true;
        safe_logger (
            spdlog::level::info, "requested impedance mode {}", impedance_mode ? "on" : "off");
        return (int)BrainFlowExitCodes::STATUS_OK;
    }
    if (config == "get_gain")
    {
        int gain = applied_gain;
        response = std::to_string ((gain > 0) ? gain : requested_gain.load ());
        return (int)BrainFlowExitCodes::STATUS_OK;
    }
    safe_logger (spdlog::level::err,
        "unsupported command '{}', use gain:<1|2|4|6|8|12|24>, impedance:<on|off> or get_gain",
        config);
    return (int)BrainFlowExitCodes::INVALID_ARGUMENTS_ERROR;
}

void HaloUDP::read_thread ()
{
    int num_rows = board_descr["default"]["num_rows"];
    int num_rows_aux = board_descr["auxiliary"]["num_rows"];
    double *package = new double[num_rows];
    double *package_aux = new double[num_rows_aux];
    unsigned char buf[2048];
    double last_hello = get_timestamp ();
    double last_rx = last_hello;
    bool timeout_logged = false;

    while (keep_alive)
    {
        double now = get_timestamp ();
        if (hello_pending.exchange (false) || (now - last_hello >= HALO_HELLO_INTERVAL_S))
        {
            send_hello (socket);
            last_hello = now;
        }
        int len = socket->recv (buf, (int)sizeof (buf));
        double recv_time = get_timestamp ();
        if (len < 4)
        {
            if ((!timeout_logged) && (recv_time - last_rx > 3.0))
            {
                safe_logger (
                    spdlog::level::warn, "no data from the Halo for {:.0f} s", recv_time - last_rx);
                timeout_logged = true;
            }
            continue;
        }
        uint32_t magic = read_u32 (buf);
        if (magic == HALO_MAGIC_EADS)
        {
            handle_eeg_packet (buf, len, recv_time, package);
        }
        else if (magic == HALO_MAGIC_HTLM)
        {
            handle_telemetry_packet (buf, len, recv_time, package_aux);
        }
        else
        {
            continue;
        }
        if (timeout_logged)
        {
            safe_logger (spdlog::level::info, "data from the Halo again");
            timeout_logged = false;
        }
        last_rx = recv_time;
    }
    delete[] package;
    delete[] package_aux;
}

// Samples are evenly spaced on the headset's clock, so timestamps follow the sample counter:
// t = offset + index / rate. The offset tracks the smallest latency seen (recv time minus the
// time of the newest sample in the datagram), which removes WiFi jitter, and may rise slowly so
// it follows a headset clock that drifts against the host clock.
double HaloUDP::update_time_offset (double recv_time, uint32_t last_index)
{
    double rate = (double)board_descr["default"]["sampling_rate"].get<int> ();
    double estimate = recv_time - (double)last_index / rate;
    if (!have_time_offset)
    {
        time_offset = estimate;
        have_time_offset = true;
    }
    else
    {
        double allowed =
            time_offset + HALO_CLOCK_DRIFT_ALLOWANCE * (recv_time - last_offset_update);
        time_offset = (estimate < allowed) ? estimate : allowed;
    }
    last_offset_update = recv_time;
    return time_offset;
}

void HaloUDP::handle_eeg_packet (
    const unsigned char *buf, int len, double recv_time, double *package)
{
    if (len < HALO_EADS_HEADER_BYTES)
    {
        return;
    }
    uint32_t first_sample = read_u32 (buf + 8);
    int n_samples = read_u16 (buf + 12);
    int sample_bytes = read_u16 (buf + 14);
    if ((sample_bytes != HALO_SAMPLE_BYTES) || (n_samples == 0) ||
        (len < HALO_EADS_HEADER_BYTES + n_samples * sample_bytes))
    {
        safe_logger (spdlog::level::trace, "invalid EEG packet, {} bytes", len);
        return;
    }

    if (have_expected_sample)
    {
        int64_t gap = (int64_t)first_sample - (int64_t)expected_sample;
        if (gap > 0)
        {
            safe_logger (spdlog::level::warn, "lost {} samples", gap);
        }
        else if (gap < 0)
        {
            if (-gap <= HALO_RESYNC_SAMPLES)
            {
                return; // reordered or duplicated datagram
            }
            safe_logger (spdlog::level::info, "Halo sample counter restarted, resyncing");
            have_time_offset = false;
        }
    }
    have_expected_sample = true;
    expected_sample = first_sample + (uint32_t)n_samples;

    // Scale with the gain the headset reports as applied, not the requested one, so samples are
    // right while a gain change is still in flight.
    int gain = applied_gain;
    if (gain <= 0)
    {
        if (recv_time - stream_start_time < HALO_GAIN_WAIT_S)
        {
            return; // telemetry comes at 20 Hz, so this drops at most the first datagram or two
        }
        gain = requested_gain;
        if (!gain_warning_shown)
        {
            safe_logger (spdlog::level::warn,
                "the Halo does not report its gain, scaling with the requested gain {}", gain);
            gain_warning_shown = true;
        }
    }
    double scale = HALO_VREF / (double)(1 << 23) / (double)gain * 1e6; // microvolts per LSB
    double rate = (double)board_descr["default"]["sampling_rate"].get<int> ();
    double offset = update_time_offset (recv_time, first_sample + (uint32_t)n_samples - 1);

    const std::vector<int> eeg_channels = board_descr["default"]["eeg_channels"];
    const std::vector<int> other_channels = board_descr["default"]["other_channels"];
    int timestamp_channel = board_descr["default"]["timestamp_channel"];
    int package_num_channel = board_descr["default"]["package_num_channel"];
    int marker_channel = board_descr["default"]["marker_channel"];

    for (int s = 0; s < n_samples; s++)
    {
        const unsigned char *frame = buf + HALO_EADS_HEADER_BYTES + s * HALO_SAMPLE_BYTES;
        uint32_t index = first_sample + (uint32_t)s;
        // status word: 1100 | LOFF_STATP[7:0] | LOFF_STATN[7:0] | GPIO[7:4]
        int lead_off_p = ((frame[0] & 0x0F) << 4) | (frame[1] >> 4);
        for (int ch = 0; ch < HALO_NUM_CHANNELS; ch++)
        {
            const unsigned char *p = frame + HALO_STATUS_BYTES + 3 * ch;
            int32_t code = ((int32_t)p[0] << 16) | ((int32_t)p[1] << 8) | (int32_t)p[2];
            if (code & 0x800000)
            {
                code -= 0x1000000;
            }
            package[eeg_channels[ch]] = (double)code * scale;
            package[other_channels[ch]] = (double)((lead_off_p >> ch) & 1);
        }
        package[package_num_channel] = (double)index;
        package[timestamp_channel] = offset + (double)index / rate;
        package[marker_channel] = 0.0;
        push_package (package);
    }
}

void HaloUDP::handle_telemetry_packet (
    const unsigned char *buf, int len, double recv_time, double *package)
{
    if (len < HALO_HTLM_BASE_BYTES)
    {
        return;
    }
    const std::vector<int> accel_channels = board_descr["auxiliary"]["accel_channels"];
    const std::vector<int> other_channels = board_descr["auxiliary"]["other_channels"];
    int num_rows = board_descr["auxiliary"]["num_rows"];
    for (int i = 0; i < num_rows; i++)
    {
        package[i] = 0.0;
    }

    package[board_descr["auxiliary"]["package_num_channel"].get<int> ()] = read_u32 (buf + 4);
    package[board_descr["auxiliary"]["battery_channel"].get<int> ()] = read_u16 (buf + 8);
    package[other_channels[0]] = read_u16 (buf + 10); // battery mV
    package[other_channels[3]] = read_u16 (buf + 12); // BQ27441 Flags()
    for (int i = 0; i < 3; i++)
    {
        package[accel_channels[i]] = read_i16 (buf + 14 + 2 * i) / HALO_ACCEL_LSB_PER_G;
    }
    if (len >= HALO_HTLM_EXT_BYTES)
    {
        package[other_channels[1]] = read_i16 (buf + 20); // mA, negative while discharging
        package[other_channels[2]] = buf[22];             // state of health, %
    }
    if (len >= HALO_HTLM_MODE_BYTES)
    {
        int gain = buf[24];
        package[other_channels[4]] = gain;
        package[other_channels[5]] = buf[25]; // bit0 impedance, bit1 contact detection
        if (is_valid_gain (gain))
        {
            applied_gain = gain;
        }
    }
    package[board_descr["auxiliary"]["timestamp_channel"].get<int> ()] = recv_time;
    push_package (package, (int)BrainFlowPresets::AUXILIARY_PRESET);
}
