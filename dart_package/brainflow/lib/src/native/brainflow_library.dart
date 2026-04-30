import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

String _joinLibraryPath(String basePath, String fileName) {
  final sep = Platform.pathSeparator;
  if (basePath.endsWith(sep)) {
    return '$basePath$fileName';
  }
  return '$basePath$sep$fileName';
}

DynamicLibrary openBrainFlowLibrary({
  required String envVar,
  required String macosName,
  required String linuxName,
  required String windowsName,
}) {
  final customPath = Platform.environment[envVar];
  if (customPath != null && customPath.isNotEmpty) {
    return DynamicLibrary.open(customPath);
  }

  final commonDir = Platform.environment['BRAINFLOW_LIB_DIR'];
  if (commonDir != null && commonDir.isNotEmpty) {
    if (Platform.isMacOS) {
      return DynamicLibrary.open(_joinLibraryPath(commonDir, macosName));
    }
    if (Platform.isLinux) {
      return DynamicLibrary.open(_joinLibraryPath(commonDir, linuxName));
    }
    if (Platform.isWindows) {
      return DynamicLibrary.open(_joinLibraryPath(commonDir, windowsName));
    }
  }

  if (Platform.isMacOS) {
    return DynamicLibrary.open(macosName);
  }
  if (Platform.isLinux) {
    return DynamicLibrary.open(linuxName);
  }
  if (Platform.isWindows) {
    return DynamicLibrary.open(windowsName);
  }
  throw UnsupportedError('Unsupported platform for BrainFlow dynamic libraries');
}

extension NativeUtf8Helpers on String {
  Pointer<Utf8> toNativeUtf8Alloc() => toNativeUtf8(allocator: calloc);
}
