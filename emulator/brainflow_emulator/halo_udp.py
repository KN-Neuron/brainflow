import logging
import math
import socket
import struct
import subprocess
import sys
import threading
import time

from brainflow_emulator.emulate_common import TestFailureError, log_multilines

# Emulates the BrainAccess Halo running the WiFi/UDP firmware (HALO_UDP_BOARD).
# With a command it runs the command against the emulator and fails if the command fails (CI);
# without one it serves until interrupted.
#
# The signal is deterministic so tests can check scaling: channel k (1-based) carries a
# 10 * k Hz sine of 100 * k uV, and the O2 electrode (channel 4) reports lead-off.

HELO = 0x4F4C4548
WGET = 0x54454757
WCUR = 0x52554357
EADS = 0x53444145
HTLM = 0x4D4C5448

SAMPLING_RATE = 250
SAMPLES_PER_PACKET = 20
SAMPLE_BYTES = 15
GAINS = (1, 2, 4, 6, 8, 12, 24)
VREF = 4.5
LEAD_OFF_CHANNEL = 4


def test_socket(cmd_list):
    logging.info('Running %s' % ' '.join([str(x) for x in cmd_list]))
    process = subprocess.Popen(cmd_list, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    stdout, stderr = process.communicate()

    log_multilines(logging.info, stdout)
    log_multilines(logging.info, stderr)

    if process.returncode != 0:
        raise TestFailureError('Test failed with exit code %s' % str(process.returncode), process.returncode)

    return stdout, stderr


def encode_sample(index, gain, lead_off_mask):
    t = index / SAMPLING_RATE
    # status word: 1100 | LOFF_STATP[7:0] | LOFF_STATN[7:0] | GPIO[7:4]
    status = (0xC << 20) | (lead_off_mask << 12)
    frame = bytearray(status.to_bytes(3, 'big'))
    for ch in range(1, 5):
        uv = 100.0 * ch * math.sin(2 * math.pi * 10 * ch * t)
        code = int(round(uv * 1e-6 * gain * (1 << 23) / VREF))
        frame += (code & 0xFFFFFF).to_bytes(3, 'big')
    return frame


class HaloEmulator(threading.Thread):

    def __init__(self, ip='127.0.0.1', port=3333):
        threading.Thread.__init__(self)
        self.sock = socket.socket(family=socket.AF_INET, type=socket.SOCK_DGRAM)
        self.sock.settimeout(0.01)
        self.sock.bind((ip, port))
        self.client = None
        self.gain = 24
        self.impedance = False
        self.keep_alive = True

    def handle(self, msg, addr):
        if len(msg) < 4:
            return
        magic = struct.unpack_from('<I', msg)[0]
        if magic == WGET:
            ssid = b'emulator'
            self.sock.sendto(struct.pack('<IBB', WCUR, 0, len(ssid)) + ssid, addr)
        elif magic == HELO:
            if addr != self.client:
                logging.info('client %s:%d', addr[0], addr[1])
            self.client = addr
            self.impedance = len(msg) >= 5 and bool(msg[4] & 0x01)
            if len(msg) >= 6 and msg[5] in GAINS:
                self.gain = msg[5]

    def run(self):
        sample_index = 0
        eeg_seq = 0
        tlm_seq = 0
        start = time.time()
        next_tlm = start
        while self.keep_alive:
            try:
                msg, addr = self.sock.recvfrom(128)
                self.handle(msg, addr)
            except socket.timeout:
                pass
            if self.client is None:
                start = time.time()
                next_tlm = start
                continue
            now = time.time()
            if now >= next_tlm:
                # soc, mV, flags (discharging), accel 1 g on z, mA, health, health status, gain, mode
                tlm = struct.pack('<IIHHHhhhhBBBB', HTLM, tlm_seq, 80, 3900, 0x0001, 0, 0, 256,
                                  -60, 95, 3, self.gain, (0x01 if self.impedance else 0) | 0x02)
                self.send(tlm)
                tlm_seq += 1
                next_tlm += 1.0 / 20
            due = int((now - start) * SAMPLING_RATE)
            if due - sample_index >= SAMPLES_PER_PACKET:
                body = bytearray()
                for i in range(SAMPLES_PER_PACKET):
                    body += encode_sample(sample_index + i, self.gain, 1 << (LEAD_OFF_CHANNEL - 1))
                header = struct.pack('<IIIHH', EADS, eeg_seq, sample_index, SAMPLES_PER_PACKET,
                                     SAMPLE_BYTES)
                self.send(header + body)
                eeg_seq += 1
                sample_index += SAMPLES_PER_PACKET
        self.sock.close()

    def send(self, data):
        try:
            self.sock.sendto(data, self.client)
        except OSError as e:
            logging.debug('send failed: %s', e)


def main(cmd_list):
    server_thread = HaloEmulator()
    server_thread.start()
    try:
        if cmd_list:
            test_socket(cmd_list)
        else:
            logging.info('Halo emulator on 127.0.0.1:3333, Ctrl+C to stop')
            while True:
                time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        server_thread.keep_alive = False
        server_thread.join()


if __name__ == '__main__':
    logging.basicConfig(format='%(asctime)s %(levelname)-8s %(message)s', level=logging.INFO)
    main(sys.argv[1:])
