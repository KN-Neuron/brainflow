import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'brainflow_exception.dart';
import 'enums.dart';
import 'models.dart';
import 'native/brainflow_library.dart';
import 'native/ml_module_bindings.dart';

final class MLModel {
  MLModel(this.modelParams)
      : _bindings = MlModuleBindings(),
        _serializedParams = modelParams.toJson();

  final BrainFlowModelParams modelParams;
  final MlModuleBindings _bindings;
  final String _serializedParams;

  static final MlModuleBindings _staticBindings = MlModuleBindings();

  static void setLogLevel(int level) {
    checkExitCode(_staticBindings.setLogLevel(level), 'Unable to set ML logger level');
  }

  static void enableMlLogger() => setLogLevel(LogLevels.levelInfo);

  static void disableMlLogger() => setLogLevel(LogLevels.levelOff);

  static void enableDevMlLogger() => setLogLevel(LogLevels.levelTrace);

  static void setLogFile(String filePath) {
    final cPath = filePath.toNativeUtf8Alloc();
    try {
      checkExitCode(_staticBindings.setLogFile(cPath), 'Unable to set ML logger file');
    } finally {
      calloc.free(cPath);
    }
  }

  static void logMessage(int level, String message) {
    final cMessage = message.toNativeUtf8Alloc();
    try {
      checkExitCode(_staticBindings.logMessage(level, cMessage), 'Unable to write ML logger message');
    } finally {
      calloc.free(cMessage);
    }
  }

  static void releaseAll() {
    checkExitCode(_staticBindings.releaseAll(), 'Unable to release all ML classifiers');
  }

  static String getVersion() {
    final buffer = calloc<Uint8>(128);
    final len = calloc<Int32>();
    try {
      checkExitCode(_staticBindings.getVersion(buffer, len, 128), 'Unable to get ML module version');
      return utf8.decode(buffer.asTypedList(len.value));
    } finally {
      calloc.free(buffer);
      calloc.free(len);
    }
  }

  void prepare() {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.prepare(cParams), 'Unable to prepare ML model');
    } finally {
      calloc.free(cParams);
    }
  }

  List<double> predict(List<double> data) {
    final cData = calloc<Double>(data.length);
    cData.asTypedList(data.length).setAll(0, data);
    final output = calloc<Double>(modelParams.maxArraySize);
    final outputLen = calloc<Int32>();
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(
        _bindings.predict(cData, data.length, output, outputLen, cParams),
        'Unable to run ML prediction',
      );
      return output.asTypedList(outputLen.value).toList(growable: false);
    } finally {
      calloc.free(cData);
      calloc.free(output);
      calloc.free(outputLen);
      calloc.free(cParams);
    }
  }

  void release() {
    final cParams = _serializedParams.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.release(cParams), 'Unable to release ML model');
    } finally {
      calloc.free(cParams);
    }
  }
}
