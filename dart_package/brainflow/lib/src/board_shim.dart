import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'brainflow_exception.dart';
import 'enums.dart';
import 'models.dart';
import 'native/board_controller_bindings.dart';
import 'native/brainflow_library.dart';

final class BoardShim {
  BoardShim(this.boardId, this.params)
      : _bindings = BoardControllerBindings(),
        _serializedParams = params.toJson();

  final int boardId;
  final BrainFlowInputParams params;
  final BoardControllerBindings _bindings;
  final String _serializedParams;

  static final BoardControllerBindings _staticBindings = BoardControllerBindings();

  static void setLogLevel(int level) {
    checkExitCode(_staticBindings.setLogLevel(level), 'Unable to set board logger level');
  }

  static void enableBoardLogger() => setLogLevel(LogLevels.levelInfo);

  static void disableBoardLogger() => setLogLevel(LogLevels.levelOff);

  static void enableDevBoardLogger() => setLogLevel(LogLevels.levelTrace);

  static void setLogFile(String filePath) {
    final cPath = filePath.toNativeUtf8Alloc();
    try {
      checkExitCode(_staticBindings.setLogFile(cPath), 'Unable to set board logger file');
    } finally {
      calloc.free(cPath);
    }
  }

  static void logMessage(int level, String message) {
    final cMessage = message.toNativeUtf8Alloc();
    try {
      checkExitCode(_staticBindings.logMessage(level, cMessage), 'Unable to log board message');
    } finally {
      calloc.free(cMessage);
    }
  }

  static void releaseAllSessions() {
    checkExitCode(_staticBindings.releaseAllSessions(), 'Unable to release all sessions');
  }

  static String getVersion() {
    final buffer = calloc<Uint8>(128);
    final length = calloc<Int32>();
    try {
      checkExitCode(_staticBindings.getVersion(buffer, length, 128), 'Unable to get board controller version');
      return utf8.decode(buffer.asTypedList(length.value));
    } finally {
      calloc.free(buffer);
      calloc.free(length);
    }
  }

  static String getBoardDescr(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    final buffer = calloc<Uint8>(16384);
    final length = calloc<Int32>();
    try {
      checkExitCode(_staticBindings.getBoardDescr(boardId, preset, buffer.cast<Utf8>(), length, 16384), 'Unable to get board description');
      return utf8.decode(buffer.asTypedList(length.value));
    } finally {
      calloc.free(buffer);
      calloc.free(length);
    }
  }

  static int getSamplingRate(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    return _callBoardIntGetter(_staticBindings.getSamplingRate, boardId, preset, 'Unable to get sampling rate');
  }

  static int getPackageNumChannel(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    return _callBoardIntGetter(_staticBindings.getPackageNumChannel, boardId, preset, 'Unable to get package num channel');
  }

  static int getTimestampChannel(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    return _callBoardIntGetter(_staticBindings.getTimestampChannel, boardId, preset, 'Unable to get timestamp channel');
  }

  static int getMarkerChannel(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    return _callBoardIntGetter(_staticBindings.getMarkerChannel, boardId, preset, 'Unable to get marker channel');
  }

  static int getBatteryChannel(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    return _callBoardIntGetter(_staticBindings.getBatteryChannel, boardId, preset, 'Unable to get battery channel');
  }

  static int getNumRows(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    return _callBoardIntGetter(_staticBindings.getNumRows, boardId, preset, 'Unable to get num rows');
  }

  static String getEegNames(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    final buffer = calloc<Uint8>(8192);
    final length = calloc<Int32>();
    try {
      checkExitCode(_staticBindings.getEegNames(boardId, preset, buffer.cast<Utf8>(), length, 8192), 'Unable to get EEG names');
      return utf8.decode(buffer.asTypedList(length.value));
    } finally {
      calloc.free(buffer);
      calloc.free(length);
    }
  }

  static String getDeviceName(int boardId, {int preset = BrainFlowPresets.defaultPreset}) {
    final buffer = calloc<Uint8>(1024);
    final length = calloc<Int32>();
    try {
      checkExitCode(_staticBindings.getDeviceName(boardId, preset, buffer.cast<Utf8>(), length, 1024), 'Unable to get device name');
      return utf8.decode(buffer.asTypedList(length.value));
    } finally {
      calloc.free(buffer);
      calloc.free(length);
    }
  }

  static List<int> getBoardPresets(int boardId) {
    final values = calloc<Int32>(64);
    final length = calloc<Int32>();
    try {
      checkExitCode(_staticBindings.getBoardPresets(boardId, values, length), 'Unable to get board presets');
      return values.asTypedList(length.value).toList(growable: false);
    } finally {
      calloc.free(values);
      calloc.free(length);
    }
  }

  static List<int> getExgChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getExgChannels, boardId, preset, 'Unable to get EXG channels');

  static List<int> getEegChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getEegChannels, boardId, preset, 'Unable to get EEG channels');

  static List<int> getEmgChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getEmgChannels, boardId, preset, 'Unable to get EMG channels');

  static List<int> getEcgChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getEcgChannels, boardId, preset, 'Unable to get ECG channels');

  static List<int> getEogChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getEogChannels, boardId, preset, 'Unable to get EOG channels');

  static List<int> getPpgChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getPpgChannels, boardId, preset, 'Unable to get PPG channels');

  static List<int> getOpticalChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getOpticalChannels, boardId, preset, 'Unable to get optical channels');

  static List<int> getEdaChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getEdaChannels, boardId, preset, 'Unable to get EDA channels');

  static List<int> getAccelChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getAccelChannels, boardId, preset, 'Unable to get accel channels');

  static List<int> getRotationChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getRotationChannels, boardId, preset, 'Unable to get rotation channels');

  static List<int> getAnalogChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getAnalogChannels, boardId, preset, 'Unable to get analog channels');

  static List<int> getGyroChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getGyroChannels, boardId, preset, 'Unable to get gyro channels');

  static List<int> getOtherChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getOtherChannels, boardId, preset, 'Unable to get other channels');

  static List<int> getTemperatureChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getTemperatureChannels, boardId, preset, 'Unable to get temperature channels');

  static List<int> getResistanceChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getResistanceChannels, boardId, preset, 'Unable to get resistance channels');

  static List<int> getMagnetometerChannels(int boardId, {int preset = BrainFlowPresets.defaultPreset}) =>
      _getChannels(_staticBindings.getMagnetometerChannels, boardId, preset, 'Unable to get magnetometer channels');

  void prepareSession() {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.prepareSession(boardId, cParams), 'Unable to prepare session');
    } finally {
      calloc.free(cParams);
    }
  }

  bool isPrepared() {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final prepared = calloc<Int32>();
    try {
      checkExitCode(_bindings.isPrepared(prepared, boardId, cParams), 'Unable to query prepared state');
      return prepared.value != 0;
    } finally {
      calloc.free(cParams);
      calloc.free(prepared);
    }
  }

  void startStream({int bufferSize = 450000, String streamerParams = ''}) {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final cStreamer = streamerParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.startStream(bufferSize, cStreamer, boardId, cParams), 'Unable to start stream');
    } finally {
      calloc.free(cParams);
      calloc.free(cStreamer);
    }
  }

  void stopStream() {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.stopStream(boardId, cParams), 'Unable to stop stream');
    } finally {
      calloc.free(cParams);
    }
  }

  void releaseSession() {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.releaseSession(boardId, cParams), 'Unable to release session');
    } finally {
      calloc.free(cParams);
    }
  }

  void addStreamer(String streamer, {int preset = BrainFlowPresets.defaultPreset}) {
    final cStreamer = streamer.toNativeUtf8Alloc();
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.addStreamer(cStreamer, preset, boardId, cParams), 'Unable to add streamer');
    } finally {
      calloc.free(cStreamer);
      calloc.free(cParams);
    }
  }

  void deleteStreamer(String streamer, {int preset = BrainFlowPresets.defaultPreset}) {
    final cStreamer = streamer.toNativeUtf8Alloc();
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.deleteStreamer(cStreamer, preset, boardId, cParams), 'Unable to delete streamer');
    } finally {
      calloc.free(cStreamer);
      calloc.free(cParams);
    }
  }

  int getBoardDataCount({int preset = BrainFlowPresets.defaultPreset}) {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final count = calloc<Int32>();
    try {
      checkExitCode(_bindings.getBoardDataCount(preset, count, boardId, cParams), 'Unable to get board data count');
      return count.value;
    } finally {
      calloc.free(cParams);
      calloc.free(count);
    }
  }

  int getBoardSamplingRate({int preset = BrainFlowPresets.defaultPreset}) {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final rate = calloc<Int32>();
    try {
      checkExitCode(_bindings.getBoardSamplingRate(preset, rate, boardId, cParams), 'Unable to get board sampling rate');
      return rate.value;
    } finally {
      calloc.free(cParams);
      calloc.free(rate);
    }
  }

  List<List<double>> getCurrentBoardData(int numSamples, {int preset = BrainFlowPresets.defaultPreset}) {
    final numRows = BoardShim.getNumRows(boardId, preset: preset);
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final returned = calloc<Int32>();
    final data = calloc<Double>(numRows * numSamples);
    try {
      checkExitCode(
        _bindings.getCurrentBoardData(numSamples, preset, data, returned, boardId, cParams),
        'Unable to get current board data',
      );
      return _reshape2d(data.asTypedList(numRows * returned.value), numRows, returned.value);
    } finally {
      calloc.free(cParams);
      calloc.free(returned);
      calloc.free(data);
    }
  }

  List<List<double>> getBoardData({int preset = BrainFlowPresets.defaultPreset}) {
    final count = getBoardDataCount(preset: preset);
    return getBoardDataWithCount(count, preset: preset);
  }

  List<List<double>> getBoardDataWithCount(int dataCount, {int preset = BrainFlowPresets.defaultPreset}) {
    final numRows = BoardShim.getNumRows(boardId, preset: preset);
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final data = calloc<Double>(numRows * dataCount);
    try {
      checkExitCode(_bindings.getBoardData(dataCount, preset, data, boardId, cParams), 'Unable to get board data');
      return _reshape2d(data.asTypedList(numRows * dataCount), numRows, dataCount);
    } finally {
      calloc.free(cParams);
      calloc.free(data);
    }
  }

  String configBoard(String command) {
    final cCommand = command.toNativeUtf8Alloc();
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final responseLen = calloc<Int32>();
    final responseBuffer = calloc<Uint8>(16384);
    try {
      checkExitCode(
        _bindings.configBoard(cCommand, responseBuffer.cast<Utf8>(), responseLen, 16384, boardId, cParams),
        'Unable to config board',
      );
      return utf8.decode(responseBuffer.asTypedList(responseLen.value));
    } finally {
      calloc.free(cCommand);
      calloc.free(cParams);
      calloc.free(responseLen);
      calloc.free(responseBuffer);
    }
  }

  void configBoardWithBytes(List<int> bytes) {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    final cBytes = calloc<Uint8>(bytes.length);
    cBytes.asTypedList(bytes.length).setAll(0, bytes);
    try {
      checkExitCode(_bindings.configBoardWithBytes(cBytes, bytes.length, boardId, cParams), 'Unable to config board with bytes');
    } finally {
      calloc.free(cParams);
      calloc.free(cBytes);
    }
  }

  void insertMarker(double value, {int preset = BrainFlowPresets.defaultPreset}) {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.insertMarker(value, preset, boardId, cParams), 'Unable to insert marker');
    } finally {
      calloc.free(cParams);
    }
  }

  static int _callBoardIntGetter(
    int Function(int, int, Pointer<Int32>) getter,
    int boardId,
    int preset,
    String message,
  ) {
    final out = calloc<Int32>();
    try {
      checkExitCode(getter(boardId, preset, out), message);
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  static List<int> _getChannels(
    int Function(int, int, Pointer<Int32>, Pointer<Int32>) getter,
    int boardId,
    int preset,
    String message,
  ) {
    final channels = calloc<Int32>(512);
    final len = calloc<Int32>();
    try {
      checkExitCode(getter(boardId, preset, channels, len), message);
      return channels.asTypedList(len.value).toList(growable: false);
    } finally {
      calloc.free(channels);
      calloc.free(len);
    }
  }
}

List<List<double>> _reshape2d(List<double> flat, int rows, int cols) {
  final output = List<List<double>>.generate(rows, (_) => List<double>.filled(cols, 0.0));
  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      output[row][col] = flat[row * cols + col];
    }
  }
  return output;
}
