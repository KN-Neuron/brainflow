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
    prepare = _lib.lookupFunction<_PrepareNative, _PrepareDart>('prepare');
    predict = _lib.lookupFunction<_PredictNative, _PredictDart>('predict');
    release = _lib.lookupFunction<_ReleaseNative, _ReleaseDart>('release');
    releaseAll = _lib.lookupFunction<_ReleaseAllNative, _ReleaseAllDart>('release_all');

    setLogLevel = _lib.lookupFunction<_SetLogLevelNative, _SetLogLevelDart>('set_log_level_ml_module');
    setLogFile = _lib.lookupFunction<_SetLogFileNative, _SetLogFileDart>('set_log_file_ml_module');
    logMessage = _lib.lookupFunction<_LogMessageNative, _LogMessageDart>('log_message_ml_module');

    getVersion = _lib.lookupFunction<_GetVersionNative, _GetVersionDart>('get_version_ml_module');
  }

  final DynamicLibrary _lib;

  late final _PrepareDart prepare;
  late final _PredictDart predict;
  late final _ReleaseDart release;
  late final _ReleaseAllDart releaseAll;

  late final _SetLogLevelDart setLogLevel;
  late final _SetLogFileDart setLogFile;
  late final _LogMessageDart logMessage;

  late final _GetVersionDart getVersion;
}

typedef _PrepareNative = Int32 Function(Pointer<Utf8>);
typedef _PrepareDart = int Function(Pointer<Utf8>);

typedef _PredictNative = Int32 Function(Pointer<Double>, Int32, Pointer<Double>, Pointer<Int32>, Pointer<Utf8>);
typedef _PredictDart = int Function(Pointer<Double>, int, Pointer<Double>, Pointer<Int32>, Pointer<Utf8>);

typedef _ReleaseNative = Int32 Function(Pointer<Utf8>);
typedef _ReleaseDart = int Function(Pointer<Utf8>);

typedef _ReleaseAllNative = Int32 Function();
typedef _ReleaseAllDart = int Function();

typedef _SetLogLevelNative = Int32 Function(Int32);
typedef _SetLogLevelDart = int Function(int);

typedef _SetLogFileNative = Int32 Function(Pointer<Utf8>);
typedef _SetLogFileDart = int Function(Pointer<Utf8>);

typedef _LogMessageNative = Int32 Function(Int32, Pointer<Utf8>);
typedef _LogMessageDart = int Function(int, Pointer<Utf8>);

typedef _GetVersionNative = Int32 Function(Pointer<Uint8>, Pointer<Int32>, Int32);
typedef _GetVersionDart = int Function(Pointer<Uint8>, Pointer<Int32>, int);
