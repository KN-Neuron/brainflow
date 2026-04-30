import 'dart:convert';

import 'enums.dart';

class BrainFlowInputParams {
  BrainFlowInputParams({
    this.serialPort = '',
    this.macAddress = '',
    this.ipAddress = '',
    this.ipAddressAux = '',
    this.ipAddressAnc = '',
    this.ipPort = 0,
    this.ipPortAux = 0,
    this.ipPortAnc = 0,
    this.ipProtocol = IpProtocolTypes.noIpProtocol,
    this.otherInfo = '',
    this.timeout = 0,
    this.serialNumber = '',
    this.file = '',
    this.fileAux = '',
    this.fileAnc = '',
    this.masterBoard = BoardIds.noBoard,
  });

  final String serialPort;
  final String macAddress;
  final String ipAddress;
  final String ipAddressAux;
  final String ipAddressAnc;
  final int ipPort;
  final int ipPortAux;
  final int ipPortAnc;
  final int ipProtocol;
  final String otherInfo;
  final int timeout;
  final String serialNumber;
  final String file;
  final String fileAux;
  final String fileAnc;
  final int masterBoard;

  Map<String, dynamic> toMap() => {
        'serial_port': serialPort,
        'mac_address': macAddress,
        'ip_address': ipAddress,
        'ip_address_aux': ipAddressAux,
        'ip_address_anc': ipAddressAnc,
        'ip_port': ipPort,
        'ip_port_aux': ipPortAux,
        'ip_port_anc': ipPortAnc,
        'ip_protocol': ipProtocol,
        'other_info': otherInfo,
        'timeout': timeout,
        'serial_number': serialNumber,
        'file': file,
        'file_aux': fileAux,
        'file_anc': fileAnc,
        'master_board': masterBoard,
      };

  String toJson() => jsonEncode(toMap());
}

class BrainFlowModelParams {
  BrainFlowModelParams({
    required this.metric,
    required this.classifier,
    this.file = '',
    this.otherInfo = '',
    this.outputName = '',
    this.maxArraySize = 8192,
  });

  final int metric;
  final int classifier;
  final String file;
  final String otherInfo;
  final String outputName;
  final int maxArraySize;

  Map<String, dynamic> toMap() => {
        'metric': metric,
        'classifier': classifier,
        'file': file,
        'other_info': otherInfo,
        'output_name': outputName,
        'max_array_size': maxArraySize,
      };

  String toJson() => jsonEncode(toMap());
}

class BrainFlowPsd {
  BrainFlowPsd({required this.amplitudes, required this.frequencies});

  final List<double> amplitudes;
  final List<double> frequencies;
}

class WaveletTransformResult {
  WaveletTransformResult({required this.coefficients, required this.lengths});

  final List<double> coefficients;
  final List<int> lengths;
}

class IcaResult {
  IcaResult({required this.w, required this.k, required this.a, required this.s});

  final List<List<double>> w;
  final List<List<double>> k;
  final List<List<double>> a;
  final List<List<double>> s;
}
