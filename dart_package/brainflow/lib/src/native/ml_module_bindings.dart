import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'brainflow_library.dart';

final class MlModuleBindings {
  MlModuleBindings()
      : _lib = openBrainFlowLibrary(
          envVar: 'BRAINFLOW_ML_MODULE_LIB_PATH',
          macosName: 'libMLModule.dylib',
          linuxName: 'libMLModule.so',
          windowsName: 'MLModule.dll',
        ) {
    prepare = _lib.lookupFunction<PrepareNative, PrepareDart>('prepare');
    predict = _lib.lookupFunction<PredictNative, PredictDart>('predict');
    release = _lib.lookupFunction<ReleaseNative, ReleaseDart>('release');
    releaseAll = _lib.lookupFunction<ReleaseAllNative, ReleaseAllDart>('release_all');

    setLogLevel = _lib.lookupFunction<SetLogLevelNative, SetLogLevelDart>('set_log_level_ml_module');
    setLogFile = _lib.lookupFunction<SetLogFileNative, SetLogFileDart>('set_log_file_ml_module');
    logMessage = _lib.lookupFunction<LogMessageNative, LogMessageDart>('log_message_ml_module');

    getVersion = _lib.lookupFunction<GetVersionNative, GetVersionDart>('get_version_ml_module');
  }

  final DynamicLibrary _lib;

  late final PrepareDart prepare;
  late final PredictDart predict;
  late final ReleaseDart release;
  late final ReleaseAllDart releaseAll;

  late final SetLogLevelDart setLogLevel;
  late final SetLogFileDart setLogFile;
  late final LogMessageDart logMessage;

  late final GetVersionDart getVersion;
}

typedef PrepareNative = Int32 Function(Pointer<Utf8>);
typedef PrepareDart = int Function(Pointer<Utf8>);

typedef PredictNative = Int32 Function(Pointer<Double>, Int32, Pointer<Double>, Pointer<Int32>, Pointer<Utf8>);
typedef PredictDart = int Function(Pointer<Double>, int, Pointer<Double>, Pointer<Int32>, Pointer<Utf8>);

typedef ReleaseNative = Int32 Function(Pointer<Utf8>);
typedef ReleaseDart = int Function(Pointer<Utf8>);

typedef ReleaseAllNative = Int32 Function();
typedef ReleaseAllDart = int Function();

typedef SetLogLevelNative = Int32 Function(Int32);
typedef SetLogLevelDart = int Function(int);

typedef SetLogFileNative = Int32 Function(Pointer<Utf8>);
typedef SetLogFileDart = int Function(Pointer<Utf8>);

typedef LogMessageNative = Int32 Function(Int32, Pointer<Utf8>);
typedef LogMessageDart = int Function(int, Pointer<Utf8>);

typedef GetVersionNative = Int32 Function(Pointer<Uint8>, Pointer<Int32>, Int32);
typedef GetVersionDart = int Function(Pointer<Uint8>, Pointer<Int32>, int);
