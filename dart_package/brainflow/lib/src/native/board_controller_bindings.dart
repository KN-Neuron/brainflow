import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'brainflow_library.dart';

final class BoardControllerBindings {
  BoardControllerBindings()
      : _lib = openBrainFlowLibrary(
          envVar: 'BRAINFLOW_BOARD_CONTROLLER_LIB_PATH',
          macosName: 'libBoardController.dylib',
          linuxName: 'libBoardController.so',
          windowsName: 'BoardController.dll',
        ) {
    prepareSession = _lib.lookupFunction<_PrepareSessionNative, _PrepareSessionDart>('prepare_session');
    startStream = _lib.lookupFunction<_StartStreamNative, _StartStreamDart>('start_stream');
    stopStream = _lib.lookupFunction<_StopStreamNative, _StopStreamDart>('stop_stream');
    releaseSession = _lib.lookupFunction<_ReleaseSessionNative, _ReleaseSessionDart>('release_session');
    getCurrentBoardData = _lib.lookupFunction<_GetCurrentBoardDataNative, _GetCurrentBoardDataDart>('get_current_board_data');
    getBoardDataCount = _lib.lookupFunction<_GetBoardDataCountNative, _GetBoardDataCountDart>('get_board_data_count');
    getBoardData = _lib.lookupFunction<_GetBoardDataNative, _GetBoardDataDart>('get_board_data');
    getBoardSamplingRate = _lib.lookupFunction<_GetBoardSamplingRateNative, _GetBoardSamplingRateDart>('get_board_sampling_rate');
    configBoard = _lib.lookupFunction<_ConfigBoardNative, _ConfigBoardDart>('config_board');
    configBoardWithBytes = _lib.lookupFunction<_ConfigBoardWithBytesNative, _ConfigBoardWithBytesDart>('config_board_with_bytes');
    isPrepared = _lib.lookupFunction<_IsPreparedNative, _IsPreparedDart>('is_prepared');
    insertMarker = _lib.lookupFunction<_InsertMarkerNative, _InsertMarkerDart>('insert_marker');
    addStreamer = _lib.lookupFunction<_AddStreamerNative, _AddStreamerDart>('add_streamer');
    deleteStreamer = _lib.lookupFunction<_DeleteStreamerNative, _DeleteStreamerDart>('delete_streamer');
    releaseAllSessions = _lib.lookupFunction<_ReleaseAllSessionsNative, _ReleaseAllSessionsDart>('release_all_sessions');

    setLogLevel = _lib.lookupFunction<_SetLogLevelNative, _SetLogLevelDart>('set_log_level_board_controller');
    setLogFile = _lib.lookupFunction<_SetLogFileNative, _SetLogFileDart>('set_log_file_board_controller');
    logMessage = _lib.lookupFunction<_LogMessageNative, _LogMessageDart>('log_message_board_controller');

    getVersion = _lib.lookupFunction<_GetVersionNative, _GetVersionDart>('get_version_board_controller');
    getBoardDescr = _lib.lookupFunction<_GetBoardDescrNative, _GetBoardDescrDart>('get_board_descr');
    getSamplingRate = _lib.lookupFunction<_GetSamplingRateNative, _GetSamplingRateDart>('get_sampling_rate');
    getPackageNumChannel = _lib.lookupFunction<_GetSamplingRateNative, _GetSamplingRateDart>('get_package_num_channel');
    getTimestampChannel = _lib.lookupFunction<_GetSamplingRateNative, _GetSamplingRateDart>('get_timestamp_channel');
    getMarkerChannel = _lib.lookupFunction<_GetSamplingRateNative, _GetSamplingRateDart>('get_marker_channel');
    getBatteryChannel = _lib.lookupFunction<_GetSamplingRateNative, _GetSamplingRateDart>('get_battery_channel');
    getNumRows = _lib.lookupFunction<_GetSamplingRateNative, _GetSamplingRateDart>('get_num_rows');
    getEegNames = _lib.lookupFunction<_GetBoardDescrNative, _GetBoardDescrDart>('get_eeg_names');
    getDeviceName = _lib.lookupFunction<_GetBoardDescrNative, _GetBoardDescrDart>('get_device_name');

    getExgChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_exg_channels');
    getEegChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_eeg_channels');
    getEmgChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_emg_channels');
    getEcgChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_ecg_channels');
    getEogChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_eog_channels');
    getPpgChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_ppg_channels');
    getOpticalChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_optical_channels');
    getEdaChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_eda_channels');
    getAccelChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_accel_channels');
    getRotationChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_rotation_channels');
    getAnalogChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_analog_channels');
    getGyroChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_gyro_channels');
    getOtherChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_other_channels');
    getTemperatureChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_temperature_channels');
    getResistanceChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_resistance_channels');
    getMagnetometerChannels = _lib.lookupFunction<_GetChannelsNative, _GetChannelsDart>('get_magnetometer_channels');
    getBoardPresets = _lib.lookupFunction<_GetBoardPresetsNative, _GetBoardPresetsDart>('get_board_presets');
  }

  final DynamicLibrary _lib;

  late final _PrepareSessionDart prepareSession;
  late final _StartStreamDart startStream;
  late final _StopStreamDart stopStream;
  late final _ReleaseSessionDart releaseSession;
  late final _GetCurrentBoardDataDart getCurrentBoardData;
  late final _GetBoardDataCountDart getBoardDataCount;
  late final _GetBoardDataDart getBoardData;
  late final _GetBoardSamplingRateDart getBoardSamplingRate;
  late final _ConfigBoardDart configBoard;
  late final _ConfigBoardWithBytesDart configBoardWithBytes;
  late final _IsPreparedDart isPrepared;
  late final _InsertMarkerDart insertMarker;
  late final _AddStreamerDart addStreamer;
  late final _DeleteStreamerDart deleteStreamer;
  late final _ReleaseAllSessionsDart releaseAllSessions;

  late final _SetLogLevelDart setLogLevel;
  late final _SetLogFileDart setLogFile;
  late final _LogMessageDart logMessage;

  late final _GetVersionDart getVersion;
  late final _GetBoardDescrDart getBoardDescr;
  late final _GetSamplingRateDart getSamplingRate;
  late final _GetSamplingRateDart getPackageNumChannel;
  late final _GetSamplingRateDart getTimestampChannel;
  late final _GetSamplingRateDart getMarkerChannel;
  late final _GetSamplingRateDart getBatteryChannel;
  late final _GetSamplingRateDart getNumRows;
  late final _GetBoardDescrDart getEegNames;
  late final _GetBoardDescrDart getDeviceName;

  late final _GetChannelsDart getExgChannels;
  late final _GetChannelsDart getEegChannels;
  late final _GetChannelsDart getEmgChannels;
  late final _GetChannelsDart getEcgChannels;
  late final _GetChannelsDart getEogChannels;
  late final _GetChannelsDart getPpgChannels;
  late final _GetChannelsDart getOpticalChannels;
  late final _GetChannelsDart getEdaChannels;
  late final _GetChannelsDart getAccelChannels;
  late final _GetChannelsDart getRotationChannels;
  late final _GetChannelsDart getAnalogChannels;
  late final _GetChannelsDart getGyroChannels;
  late final _GetChannelsDart getOtherChannels;
  late final _GetChannelsDart getTemperatureChannels;
  late final _GetChannelsDart getResistanceChannels;
  late final _GetChannelsDart getMagnetometerChannels;
  late final _GetBoardPresetsDart getBoardPresets;
}

typedef _PrepareSessionNative = Int32 Function(Int32, Pointer<Utf8>);
typedef _PrepareSessionDart = int Function(int, Pointer<Utf8>);

typedef _StartStreamNative = Int32 Function(Int32, Pointer<Utf8>, Int32, Pointer<Utf8>);
typedef _StartStreamDart = int Function(int, Pointer<Utf8>, int, Pointer<Utf8>);

typedef _StopStreamNative = Int32 Function(Int32, Pointer<Utf8>);
typedef _StopStreamDart = int Function(int, Pointer<Utf8>);

typedef _ReleaseSessionNative = Int32 Function(Int32, Pointer<Utf8>);
typedef _ReleaseSessionDart = int Function(int, Pointer<Utf8>);

typedef _GetCurrentBoardDataNative = Int32 Function(
  Int32,
  Int32,
  Pointer<Double>,
  Pointer<Int32>,
  Int32,
  Pointer<Utf8>,
);
typedef _GetCurrentBoardDataDart = int Function(
  int,
  int,
  Pointer<Double>,
  Pointer<Int32>,
  int,
  Pointer<Utf8>,
);

typedef _GetBoardDataCountNative = Int32 Function(Int32, Pointer<Int32>, Int32, Pointer<Utf8>);
typedef _GetBoardDataCountDart = int Function(int, Pointer<Int32>, int, Pointer<Utf8>);

typedef _GetBoardDataNative = Int32 Function(Int32, Int32, Pointer<Double>, Int32, Pointer<Utf8>);
typedef _GetBoardDataDart = int Function(int, int, Pointer<Double>, int, Pointer<Utf8>);

typedef _GetBoardSamplingRateNative = Int32 Function(Int32, Pointer<Int32>, Int32, Pointer<Utf8>);
typedef _GetBoardSamplingRateDart = int Function(int, Pointer<Int32>, int, Pointer<Utf8>);

typedef _ConfigBoardNative = Int32 Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Int32>,
  Int32,
  Int32,
  Pointer<Utf8>,
);
typedef _ConfigBoardDart = int Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Int32>,
  int,
  int,
  Pointer<Utf8>,
);

typedef _ConfigBoardWithBytesNative = Int32 Function(Pointer<Uint8>, Int32, Int32, Pointer<Utf8>);
typedef _ConfigBoardWithBytesDart = int Function(Pointer<Uint8>, int, int, Pointer<Utf8>);

typedef _IsPreparedNative = Int32 Function(Pointer<Int32>, Int32, Pointer<Utf8>);
typedef _IsPreparedDart = int Function(Pointer<Int32>, int, Pointer<Utf8>);

typedef _InsertMarkerNative = Int32 Function(Double, Int32, Int32, Pointer<Utf8>);
typedef _InsertMarkerDart = int Function(double, int, int, Pointer<Utf8>);

typedef _AddStreamerNative = Int32 Function(Pointer<Utf8>, Int32, Int32, Pointer<Utf8>);
typedef _AddStreamerDart = int Function(Pointer<Utf8>, int, int, Pointer<Utf8>);

typedef _DeleteStreamerNative = Int32 Function(Pointer<Utf8>, Int32, Int32, Pointer<Utf8>);
typedef _DeleteStreamerDart = int Function(Pointer<Utf8>, int, int, Pointer<Utf8>);

typedef _ReleaseAllSessionsNative = Int32 Function();
typedef _ReleaseAllSessionsDart = int Function();

typedef _SetLogLevelNative = Int32 Function(Int32);
typedef _SetLogLevelDart = int Function(int);

typedef _SetLogFileNative = Int32 Function(Pointer<Utf8>);
typedef _SetLogFileDart = int Function(Pointer<Utf8>);

typedef _LogMessageNative = Int32 Function(Int32, Pointer<Utf8>);
typedef _LogMessageDart = int Function(int, Pointer<Utf8>);

typedef _GetVersionNative = Int32 Function(Pointer<Uint8>, Pointer<Int32>, Int32);
typedef _GetVersionDart = int Function(Pointer<Uint8>, Pointer<Int32>, int);

typedef _GetBoardDescrNative = Int32 Function(Int32, Int32, Pointer<Utf8>, Pointer<Int32>, Int32);
typedef _GetBoardDescrDart = int Function(int, int, Pointer<Utf8>, Pointer<Int32>, int);

typedef _GetSamplingRateNative = Int32 Function(Int32, Int32, Pointer<Int32>);
typedef _GetSamplingRateDart = int Function(int, int, Pointer<Int32>);

typedef _GetChannelsNative = Int32 Function(Int32, Int32, Pointer<Int32>, Pointer<Int32>);
typedef _GetChannelsDart = int Function(int, int, Pointer<Int32>, Pointer<Int32>);

typedef _GetBoardPresetsNative = Int32 Function(Int32, Pointer<Int32>, Pointer<Int32>);
typedef _GetBoardPresetsDart = int Function(int, Pointer<Int32>, Pointer<Int32>);
