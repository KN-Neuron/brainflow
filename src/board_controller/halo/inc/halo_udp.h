#pragma once

#include <atomic>
#include <stdint.h>
#include <string>
#include <thread>

#include "board.h"
#include "board_controller.h"
#include "socket_client_udp.h"


// BrainAccess Halo headband running the open WiFi/UDP firmware (ads1299_halo), not the vendor
// Bluetooth firmware. The host sends a "HELO" datagram to the headset's UDP port, and the headset
// streams EEG ("EADS") and telemetry ("HTLM") datagrams back to the sender of the last HELO.
class HaloUDP : public Board
{

private:
    volatile bool keep_alive;
    bool initialized;

    std::string device_ip;
    int device_port;
    SocketClientUDP *socket;
    std::thread streaming_thread;

    // Requested in every HELO, so they can be changed from any thread.
    std::atomic<int> requested_gain;
    std::atomic<bool> impedance_mode;
    std::atomic<bool> hello_pending;
    // Gain the headset reports as applied (from telemetry), -1 until known.
    std::atomic<int> applied_gain;

    // Stream state, used only by the read thread.
    bool have_expected_sample;
    uint32_t expected_sample;
    bool have_time_offset;
    double time_offset;
    double last_offset_update;
    double stream_start_time;
    bool gain_warning_shown;

    void read_thread ();
    int send_hello (SocketClientUDP *sock);
    int open_socket (SocketClientUDP **sock);
    void handle_eeg_packet (const unsigned char *buf, int len, double recv_time, double *package);
    void handle_telemetry_packet (
        const unsigned char *buf, int len, double recv_time, double *package);
    double update_time_offset (double recv_time, uint32_t last_index);

    static int resolve_ipv4 (const std::string &host, std::string &ip);
    static bool is_valid_gain (int gain);

public:
    HaloUDP (struct BrainFlowInputParams params);
    ~HaloUDP ();

    int prepare_session ();
    int start_stream (int buffer_size, const char *streamer_params);
    int stop_stream ();
    int release_session ();
    int config_board (std::string config, std::string &response);

    static constexpr int default_port = 3333;
    static constexpr const char *default_host = "halo.local";
};
