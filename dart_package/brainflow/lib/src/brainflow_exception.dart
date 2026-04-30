class BrainFlowException implements Exception {
  BrainFlowException(this.message, this.exitCode);

  final String message;
  final int exitCode;

  @override
  String toString() => 'BrainFlowException(exitCode: $exitCode, message: $message)';
}

void checkExitCode(int exitCode, String message) {
  if (exitCode != BrainFlowExitCodes.statusOk) {
    throw BrainFlowException(message, exitCode);
  }
}

abstract final class BrainFlowExitCodes {
  static const int statusOk = 0;
  static const int portAlreadyOpenError = 1;
  static const int unableToOpenPortError = 2;
  static const int serPortError = 3;
  static const int boardWriteError = 4;
  static const int incommingMsgError = 5;
  static const int initialMsgError = 6;
  static const int boardNotReadyError = 7;
  static const int streamAlreadyRunError = 8;
  static const int invalidBufferSizeError = 9;
  static const int streamThreadError = 10;
  static const int streamThreadIsNotRunning = 11;
  static const int emptyBufferError = 12;
  static const int invalidArgumentsError = 13;
  static const int unsupportedBoardError = 14;
  static const int boardNotCreatedError = 15;
  static const int anotherBoardIsCreatedError = 16;
  static const int generalError = 17;
  static const int syncTimeoutError = 18;
  static const int jsonNotFoundError = 19;
  static const int noSuchDataInJsonError = 20;
  static const int classifierIsNotPreparedError = 21;
  static const int anotherClassifierIsPreparedError = 22;
  static const int unsupportedClassifierAndMetricCombinationError = 23;
}
