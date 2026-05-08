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
    prepareSession = _lib.lookupFunction<PrepareSessionNative, PrepareSessionDart>('prepare_session');
    startStream = _lib.lookupFunction<StartStreamNative, StartStreamDart>('start_stream');
    stopStream = _lib.lookupFunction<StopStreamNative, StopStreamDart>('stop_stream');
    releaseSession = _lib.lookupFunction<ReleaseSessionNative, ReleaseSessionDart>('release_session');
    getCurrentBoardData = _lib.lookupFunction<GetCurrentBoardDataNative, GetCurrentBoardDataDart>('get_current_board_data');
    getBoardDataCount = _lib.lookupFunction<GetBoardDataCountNative, GetBoardDataCountDart>('get_board_data_count');
    getBoardData = _lib.lookupFunction<GetBoardDataNative, GetBoardDataDart>('get_board_data');
    getBoardSamplingRate = _lib.lookupFunction<GetBoardSamplingRateNative, GetBoardSamplingRateDart>('get_board_sampling_rate');
    configBoard = _lib.lookupFunction<ConfigBoardNative, ConfigBoardDart>('config_board');
    configBoardWithBytes = _lib.lookupFunction<ConfigBoardWithBytesNative, ConfigBoardWithBytesDart>('config_board_with_bytes');
    isPrepared = _lib.lookupFunction<IsPreparedNative, IsPreparedDart>('is_prepared');
    insertMarker = _lib.lookupFunction<InsertMarkerNative, InsertMarkerDart>('insert_marker');
    addStreamer = _lib.lookupFunction<AddStreamerNative, AddStreamerDart>('add_streamer');
    deleteStreamer = _lib.lookupFunction<DeleteStreamerNative, DeleteStreamerDart>('delete_streamer');
    releaseAllSessions = _lib.lookupFunction<ReleaseAllSessionsNative, ReleaseAllSessionsDart>('release_all_sessions');

    setLogLevel = _lib.lookupFunction<SetLogLevelNative, SetLogLevelDart>('set_log_level_board_controller');
    setLogFile = _lib.lookupFunction<SetLogFileNative, SetLogFileDart>('set_log_file_board_controller');
    logMessage = _lib.lookupFunction<LogMessageNative, LogMessageDart>('log_message_board_controller');

    getVersion = _lib.lookupFunction<GetVersionNative, GetVersionDart>('get_version_board_controller');
    getBoardDescr = _lib.lookupFunction<GetBoardDescrNative, GetBoardDescrDart>('get_board_descr');
    getSamplingRate = _lib.lookupFunction<GetSamplingRateNative, GetSamplingRateDart>('get_sampling_rate');
    getPackageNumChannel = _lib.lookupFunction<GetSamplingRateNative, GetSamplingRateDart>('get_package_num_channel');
    getTimestampChannel = _lib.lookupFunction<GetSamplingRateNative, GetSamplingRateDart>('get_timestamp_channel');
    getMarkerChannel = _lib.lookupFunction<GetSamplingRateNative, GetSamplingRateDart>('get_marker_channel');
    getBatteryChannel = _lib.lookupFunction<GetSamplingRateNative, GetSamplingRateDart>('get_battery_channel');
    getNumRows = _lib.lookupFunction<GetSamplingRateNative, GetSamplingRateDart>('get_num_rows');
    getEegNames = _lib.lookupFunction<GetBoardDescrNative, GetBoardDescrDart>('get_eeg_names');
    getDeviceName = _lib.lookupFunction<GetBoardDescrNative, GetBoardDescrDart>('get_device_name');

    getExgChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_exg_channels');
    getEegChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_eeg_channels');
    getEmgChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_emg_channels');
    getEcgChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_ecg_channels');
    getEogChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_eog_channels');
    getPpgChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_ppg_channels');
    getOpticalChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_optical_channels');
    getEdaChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_eda_channels');
    getAccelChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_accel_channels');
    getRotationChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_rotation_channels');
    getAnalogChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_analog_channels');
    getGyroChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_gyro_channels');
    getOtherChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_other_channels');
    getTemperatureChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_temperature_channels');
    getResistanceChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_resistance_channels');
    getMagnetometerChannels = _lib.lookupFunction<GetChannelsNative, GetChannelsDart>('get_magnetometer_channels');
    getBoardPresets = _lib.lookupFunction<GetBoardPresetsNative, GetBoardPresetsDart>('get_board_presets');
  }

  final DynamicLibrary _lib;

  late final PrepareSessionDart prepareSession;
  late final StartStreamDart startStream;
  late final StopStreamDart stopStream;
  late final ReleaseSessionDart releaseSession;
  late final GetCurrentBoardDataDart getCurrentBoardData;
  late final GetBoardDataCountDart getBoardDataCount;
  late final GetBoardDataDart getBoardData;
  late final GetBoardSamplingRateDart getBoardSamplingRate;
  late final ConfigBoardDart configBoard;
  late final ConfigBoardWithBytesDart configBoardWithBytes;
  late final IsPreparedDart isPrepared;
  late final InsertMarkerDart insertMarker;
  late final AddStreamerDart addStreamer;
  late final DeleteStreamerDart deleteStreamer;
  late final ReleaseAllSessionsDart releaseAllSessions;

  late final SetLogLevelDart setLogLevel;
  late final SetLogFileDart setLogFile;
  late final LogMessageDart logMessage;

  late final GetVersionDart getVersion;
  late final GetBoardDescrDart getBoardDescr;
  late final GetSamplingRateDart getSamplingRate;
  late final GetSamplingRateDart getPackageNumChannel;
  late final GetSamplingRateDart getTimestampChannel;
  late final GetSamplingRateDart getMarkerChannel;
  late final GetSamplingRateDart getBatteryChannel;
  late final GetSamplingRateDart getNumRows;
  late final GetBoardDescrDart getEegNames;
  late final GetBoardDescrDart getDeviceName;

  late final GetChannelsDart getExgChannels;
  late final GetChannelsDart getEegChannels;
  late final GetChannelsDart getEmgChannels;
  late final GetChannelsDart getEcgChannels;
  late final GetChannelsDart getEogChannels;
  late final GetChannelsDart getPpgChannels;
  late final GetChannelsDart getOpticalChannels;
  late final GetChannelsDart getEdaChannels;
  late final GetChannelsDart getAccelChannels;
  late final GetChannelsDart getRotationChannels;
  late final GetChannelsDart getAnalogChannels;
  late final GetChannelsDart getGyroChannels;
  late final GetChannelsDart getOtherChannels;
  late final GetChannelsDart getTemperatureChannels;
  late final GetChannelsDart getResistanceChannels;
  late final GetChannelsDart getMagnetometerChannels;
  late final GetBoardPresetsDart getBoardPresets;
}

typedef PrepareSessionNative = Int32 Function(Int32, Pointer<Utf8>);
typedef PrepareSessionDart = int Function(int, Pointer<Utf8>);

typedef StartStreamNative = Int32 Function(Int32, Pointer<Utf8>, Int32, Pointer<Utf8>);
typedef StartStreamDart = int Function(int, Pointer<Utf8>, int, Pointer<Utf8>);

typedef StopStreamNative = Int32 Function(Int32, Pointer<Utf8>);
typedef StopStreamDart = int Function(int, Pointer<Utf8>);

typedef ReleaseSessionNative = Int32 Function(Int32, Pointer<Utf8>);
typedef ReleaseSessionDart = int Function(int, Pointer<Utf8>);

typedef GetCurrentBoardDataNative = Int32 Function(
  Int32,
  Int32,
  Pointer<Double>,
  Pointer<Int32>,
  Int32,
  Pointer<Utf8>,
);
typedef GetCurrentBoardDataDart = int Function(
  int,
  int,
  Pointer<Double>,
  Pointer<Int32>,
  int,
  Pointer<Utf8>,
);

typedef GetBoardDataCountNative = Int32 Function(Int32, Pointer<Int32>, Int32, Pointer<Utf8>);
typedef GetBoardDataCountDart = int Function(int, Pointer<Int32>, int, Pointer<Utf8>);

typedef GetBoardDataNative = Int32 Function(Int32, Int32, Pointer<Double>, Int32, Pointer<Utf8>);
typedef GetBoardDataDart = int Function(int, int, Pointer<Double>, int, Pointer<Utf8>);

typedef GetBoardSamplingRateNative = Int32 Function(Int32, Pointer<Int32>, Int32, Pointer<Utf8>);
typedef GetBoardSamplingRateDart = int Function(int, Pointer<Int32>, int, Pointer<Utf8>);

typedef ConfigBoardNative = Int32 Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Int32>,
  Int32,
  Int32,
  Pointer<Utf8>,
);
typedef ConfigBoardDart = int Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Int32>,
  int,
  int,
  Pointer<Utf8>,
);

typedef ConfigBoardWithBytesNative = Int32 Function(Pointer<Uint8>, Int32, Int32, Pointer<Utf8>);
typedef ConfigBoardWithBytesDart = int Function(Pointer<Uint8>, int, int, Pointer<Utf8>);

typedef IsPreparedNative = Int32 Function(Pointer<Int32>, Int32, Pointer<Utf8>);
typedef IsPreparedDart = int Function(Pointer<Int32>, int, Pointer<Utf8>);

typedef InsertMarkerNative = Int32 Function(Double, Int32, Int32, Pointer<Utf8>);
typedef InsertMarkerDart = int Function(double, int, int, Pointer<Utf8>);

typedef AddStreamerNative = Int32 Function(Pointer<Utf8>, Int32, Int32, Pointer<Utf8>);
typedef AddStreamerDart = int Function(Pointer<Utf8>, int, int, Pointer<Utf8>);

typedef DeleteStreamerNative = Int32 Function(Pointer<Utf8>, Int32, Int32, Pointer<Utf8>);
typedef DeleteStreamerDart = int Function(Pointer<Utf8>, int, int, Pointer<Utf8>);

typedef ReleaseAllSessionsNative = Int32 Function();
typedef ReleaseAllSessionsDart = int Function();

typedef SetLogLevelNative = Int32 Function(Int32);
typedef SetLogLevelDart = int Function(int);

typedef SetLogFileNative = Int32 Function(Pointer<Utf8>);
typedef SetLogFileDart = int Function(Pointer<Utf8>);

typedef LogMessageNative = Int32 Function(Int32, Pointer<Utf8>);
typedef LogMessageDart = int Function(int, Pointer<Utf8>);

typedef GetVersionNative = Int32 Function(Pointer<Uint8>, Pointer<Int32>, Int32);
typedef GetVersionDart = int Function(Pointer<Uint8>, Pointer<Int32>, int);

typedef GetBoardDescrNative = Int32 Function(Int32, Int32, Pointer<Utf8>, Pointer<Int32>, Int32);
typedef GetBoardDescrDart = int Function(int, int, Pointer<Utf8>, Pointer<Int32>, int);

typedef GetSamplingRateNative = Int32 Function(Int32, Int32, Pointer<Int32>);
typedef GetSamplingRateDart = int Function(int, int, Pointer<Int32>);

typedef GetChannelsNative = Int32 Function(Int32, Int32, Pointer<Int32>, Pointer<Int32>);
typedef GetChannelsDart = int Function(int, int, Pointer<Int32>, Pointer<Int32>);

typedef GetBoardPresetsNative = Int32 Function(Int32, Pointer<Int32>, Pointer<Int32>);
typedef GetBoardPresetsDart = int Function(int, Pointer<Int32>, Pointer<Int32>);
