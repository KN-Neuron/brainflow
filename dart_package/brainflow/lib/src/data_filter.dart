import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'brainflow_exception.dart';
import 'enums.dart';
import 'models.dart';
import 'native/brainflow_library.dart';
import 'native/data_handler_bindings.dart';

abstract final class DataFilter {
  static final DataHandlerBindings _bindings = DataHandlerBindings();

  static void setLogLevel(int level) {
    checkExitCode(_bindings.setLogLevel(level), 'Unable to set data logger level');
  }

  static void enableDataLogger() => setLogLevel(LogLevels.levelInfo);

  static void disableDataLogger() => setLogLevel(LogLevels.levelOff);

  static void enableDevDataLogger() => setLogLevel(LogLevels.levelTrace);

  static void setLogFile(String filePath) {
    final cPath = filePath.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.setLogFile(cPath), 'Unable to set data logger file');
    } finally {
      calloc.free(cPath);
    }
  }

  static void logMessage(int level, String message) {
    final cMessage = message.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.logMessage(level, cMessage), 'Unable to write data logger message');
    } finally {
      calloc.free(cMessage);
    }
  }

  static String getVersion() {
    final buffer = calloc<Uint8>(128);
    final len = calloc<Int32>();
    try {
      checkExitCode(_bindings.getVersion(buffer, len, 128), 'Unable to get data handler version');
      return utf8.decode(buffer.asTypedList(len.value));
    } finally {
      calloc.free(buffer);
      calloc.free(len);
    }
  }

  static void performLowpass(
    List<double> data,
    int samplingRate,
    double cutoff,
    int order,
    int filterType,
    double ripple,
  ) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.performLowpass(ptr, data.length, samplingRate, cutoff, order, filterType, ripple),
        'Unable to perform lowpass',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static void performHighpass(
    List<double> data,
    int samplingRate,
    double cutoff,
    int order,
    int filterType,
    double ripple,
  ) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.performHighpass(ptr, data.length, samplingRate, cutoff, order, filterType, ripple),
        'Unable to perform highpass',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static void performBandpass(
    List<double> data,
    int samplingRate,
    double startFreq,
    double stopFreq,
    int order,
    int filterType,
    double ripple,
  ) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.performBandpass(ptr, data.length, samplingRate, startFreq, stopFreq, order, filterType, ripple),
        'Unable to perform bandpass',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static void performBandstop(
    List<double> data,
    int samplingRate,
    double startFreq,
    double stopWidth,
    int order,
    int filterType,
    double ripple,
  ) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.performBandstop(ptr, data.length, samplingRate, startFreq, stopWidth, order, filterType, ripple),
        'Unable to perform bandstop',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static void removeEnvironmentalNoise(List<double> data, int samplingRate, int noiseType) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.removeEnvironmentalNoise(ptr, data.length, samplingRate, noiseType),
        'Unable to remove environmental noise',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static void performRollingFilter(List<double> data, int period, int operation) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.performRollingFilter(ptr, data.length, period, operation),
        'Unable to perform rolling filter',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static List<double> performDownsampling(List<double> data, int period, int operation) {
    final input = _toDoublePtr(data);
    final outLen = data.length ~/ period;
    final output = calloc<Double>(outLen);
    try {
      checkExitCode(
        _bindings.performDownsampling(input, data.length, period, operation, output),
        'Unable to perform downsampling',
      );
      return output.asTypedList(outLen).toList(growable: false);
    } finally {
      calloc.free(input);
      calloc.free(output);
    }
  }

  static WaveletTransformResult performWaveletTransform(
    List<double> data,
    int wavelet,
    int decompositionLevel, {
    int extensionType = WaveletExtensionTypes.symmetric,
  }) {
    final input = _toDoublePtr(data);
    final coeffs = calloc<Double>(data.length + 2 * (40 + 1));
    final lengths = calloc<Int32>(decompositionLevel + 1);
    try {
      checkExitCode(
        _bindings.performWaveletTransform(
          input,
          data.length,
          wavelet,
          decompositionLevel,
          extensionType,
          coeffs,
          lengths,
        ),
        'Unable to perform wavelet transform',
      );
      final lengthsList = lengths.asTypedList(decompositionLevel + 1).toList(growable: false);
      final coeffCount = lengthsList.fold<int>(0, (sum, v) => sum + v);
      return WaveletTransformResult(
        coefficients: coeffs.asTypedList(coeffCount).toList(growable: false),
        lengths: lengthsList,
      );
    } finally {
      calloc.free(input);
      calloc.free(coeffs);
      calloc.free(lengths);
    }
  }

  static List<double> performInverseWaveletTransform(
    WaveletTransformResult result,
    int originalDataLen,
    int wavelet,
    int decompositionLevel, {
    int extensionType = WaveletExtensionTypes.symmetric,
  }) {
    final coeffs = _toDoublePtr(result.coefficients);
    final lengths = calloc<Int32>(result.lengths.length);
    lengths.asTypedList(result.lengths.length).setAll(0, result.lengths);
    final output = calloc<Double>(originalDataLen);
    try {
      checkExitCode(
        _bindings.performInverseWaveletTransform(
          coeffs,
          originalDataLen,
          wavelet,
          decompositionLevel,
          extensionType,
          lengths,
          output,
        ),
        'Unable to perform inverse wavelet transform',
      );
      return output.asTypedList(originalDataLen).toList(growable: false);
    } finally {
      calloc.free(coeffs);
      calloc.free(lengths);
      calloc.free(output);
    }
  }

  static void performWaveletDenoising(
    List<double> data,
    int wavelet,
    int decompositionLevel, {
    int waveletDenoising = WaveletDenoisingTypes.sureshrink,
    int threshold = ThresholdTypes.hard,
    int extensionType = WaveletExtensionTypes.symmetric,
    int noiseLevel = NoiseEstimationLevelTypes.firstLevel,
  }) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(
        _bindings.performWaveletDenoising(
          ptr,
          data.length,
          wavelet,
          decompositionLevel,
          waveletDenoising,
          threshold,
          extensionType,
          noiseLevel,
        ),
        'Unable to perform wavelet denoising',
      );
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static List<double> getWindow(int windowFunction, int windowLen) {
    final output = calloc<Double>(windowLen);
    try {
      checkExitCode(_bindings.getWindow(windowFunction, windowLen, output), 'Unable to get window');
      return output.asTypedList(windowLen).toList(growable: false);
    } finally {
      calloc.free(output);
    }
  }

  static ({List<double> real, List<double> imag}) performFft(List<double> data, int windowFunction) {
    final input = _toDoublePtr(data);
    final fftLen = (data.length ~/ 2) + 1;
    final real = calloc<Double>(fftLen);
    final imag = calloc<Double>(fftLen);
    try {
      checkExitCode(_bindings.performFft(input, data.length, windowFunction, real, imag), 'Unable to perform FFT');
      return (
        real: real.asTypedList(fftLen).toList(growable: false),
        imag: imag.asTypedList(fftLen).toList(growable: false),
      );
    } finally {
      calloc.free(input);
      calloc.free(real);
      calloc.free(imag);
    }
  }

  static List<double> performIfft(List<double> realSignal, List<double> imagSignal) {
    if (realSignal.length != imagSignal.length) {
      throw BrainFlowException('FFT arrays must have the same size', BrainFlowExitCodes.invalidArgumentsError);
    }
    final real = _toDoublePtr(realSignal);
    final imag = _toDoublePtr(imagSignal);
    final restoredLen = (realSignal.length - 1) * 2;
    final restored = calloc<Double>(restoredLen);
    try {
      checkExitCode(_bindings.performIfft(real, imag, realSignal.length, restored), 'Unable to perform IFFT');
      return restored.asTypedList(restoredLen).toList(growable: false);
    } finally {
      calloc.free(real);
      calloc.free(imag);
      calloc.free(restored);
    }
  }

  static int getNearestPowerOfTwo(int value) {
    final out = calloc<Int32>();
    try {
      checkExitCode(_bindings.getNearestPowerOfTwo(value, out), 'Unable to get nearest power of two');
      return out.value;
    } finally {
      calloc.free(out);
    }
  }

  static BrainFlowPsd getPsd(
    List<double> data,
    int samplingRate,
    int windowFunction,
  ) {
    final input = _toDoublePtr(data);
    final len = (data.length ~/ 2) + 1;
    final ampl = calloc<Double>(len);
    final freq = calloc<Double>(len);
    try {
      checkExitCode(
        _bindings.getPsd(input, data.length, samplingRate, windowFunction, ampl, freq),
        'Unable to calculate PSD',
      );
      return BrainFlowPsd(
        amplitudes: ampl.asTypedList(len).toList(growable: false),
        frequencies: freq.asTypedList(len).toList(growable: false),
      );
    } finally {
      calloc.free(input);
      calloc.free(ampl);
      calloc.free(freq);
    }
  }

  static BrainFlowPsd getPsdWelch(
    List<double> data,
    int nfft,
    int overlap,
    int samplingRate,
    int windowFunction,
  ) {
    final input = _toDoublePtr(data);
    final len = (nfft ~/ 2) + 1;
    final ampl = calloc<Double>(len);
    final freq = calloc<Double>(len);
    try {
      checkExitCode(
        _bindings.getPsdWelch(input, data.length, nfft, overlap, samplingRate, windowFunction, ampl, freq),
        'Unable to calculate PSD Welch',
      );
      return BrainFlowPsd(
        amplitudes: ampl.asTypedList(len).toList(growable: false),
        frequencies: freq.asTypedList(len).toList(growable: false),
      );
    } finally {
      calloc.free(input);
      calloc.free(ampl);
      calloc.free(freq);
    }
  }

  static void detrend(List<double> data, int operation) {
    final ptr = _toDoublePtr(data);
    try {
      checkExitCode(_bindings.detrend(ptr, data.length, operation), 'Unable to detrend data');
      _copyFromPtr(ptr, data);
    } finally {
      calloc.free(ptr);
    }
  }

  static double calcStddev(List<double> data) {
    final ptr = _toDoublePtr(data);
    final out = calloc<Double>();
    try {
      checkExitCode(_bindings.calcStddev(ptr, 0, data.length, out), 'Unable to calculate stddev');
      return out.value;
    } finally {
      calloc.free(ptr);
      calloc.free(out);
    }
  }

  static double getBandPower(List<double> ampl, List<double> freq, double freqStart, double freqEnd) {
    if (ampl.length != freq.length) {
      throw BrainFlowException('Amplitude and frequency arrays must have equal length', BrainFlowExitCodes.invalidArgumentsError);
    }
    final amplPtr = _toDoublePtr(ampl);
    final freqPtr = _toDoublePtr(freq);
    final out = calloc<Double>();
    try {
      checkExitCode(
        _bindings.getBandPower(amplPtr, freqPtr, ampl.length, freqStart, freqEnd, out),
        'Unable to calculate band power',
      );
      return out.value;
    } finally {
      calloc.free(amplPtr);
      calloc.free(freqPtr);
      calloc.free(out);
    }
  }

  static ({List<double> avg, List<double> stddev}) getCustomBandPowers(
    List<List<double>> rawData,
    List<double> startFreqs,
    List<double> stopFreqs,
    int samplingRate, {
    bool applyFilters = true,
  }) {
    final rows = rawData.length;
    if (rows == 0) {
      throw BrainFlowException('Raw data must not be empty', BrainFlowExitCodes.emptyBufferError);
    }
    final cols = rawData.first.length;
    final flat = _flatten2d(rawData);
    final rawPtr = _toDoublePtr(flat);
    final startPtr = _toDoublePtr(startFreqs);
    final stopPtr = _toDoublePtr(stopFreqs);
    final avg = calloc<Double>(startFreqs.length);
    final stddev = calloc<Double>(startFreqs.length);
    try {
      checkExitCode(
        _bindings.getCustomBandPowers(
          rawPtr,
          rows,
          cols,
          startPtr,
          stopPtr,
          startFreqs.length,
          samplingRate,
          applyFilters ? 1 : 0,
          avg,
          stddev,
        ),
        'Unable to get custom band powers',
      );
      return (
        avg: avg.asTypedList(startFreqs.length).toList(growable: false),
        stddev: stddev.asTypedList(startFreqs.length).toList(growable: false),
      );
    } finally {
      calloc.free(rawPtr);
      calloc.free(startPtr);
      calloc.free(stopPtr);
      calloc.free(avg);
      calloc.free(stddev);
    }
  }

  static double getRailedPercentage(List<double> data, int gain) {
    final ptr = _toDoublePtr(data);
    final out = calloc<Double>();
    try {
      checkExitCode(_bindings.getRailedPercentage(ptr, data.length, gain, out), 'Unable to get railed percentage');
      return out.value;
    } finally {
      calloc.free(ptr);
      calloc.free(out);
    }
  }

  static double getOxygenLevel(
    List<double> ppgIr,
    List<double> ppgRed,
    int samplingRate, {
    double coef1 = 1.5958422,
    double coef2 = -34.6596622,
    double coef3 = 112.6898759,
  }) {
    if (ppgIr.length != ppgRed.length) {
      throw BrainFlowException('PPG arrays must have equal length', BrainFlowExitCodes.invalidArgumentsError);
    }
    final ir = _toDoublePtr(ppgIr);
    final red = _toDoublePtr(ppgRed);
    final out = calloc<Double>();
    try {
      checkExitCode(
        _bindings.getOxygenLevel(ir, red, ppgIr.length, samplingRate, coef1, coef2, coef3, out),
        'Unable to get oxygen level',
      );
      return out.value;
    } finally {
      calloc.free(ir);
      calloc.free(red);
      calloc.free(out);
    }
  }

  static double getHeartRate(List<double> ppgIr, List<double> ppgRed, int samplingRate, int fftSize) {
    if (ppgIr.length != ppgRed.length) {
      throw BrainFlowException('PPG arrays must have equal length', BrainFlowExitCodes.invalidArgumentsError);
    }
    final ir = _toDoublePtr(ppgIr);
    final red = _toDoublePtr(ppgRed);
    final out = calloc<Double>();
    try {
      checkExitCode(_bindings.getHeartRate(ir, red, ppgIr.length, samplingRate, fftSize, out), 'Unable to get heart rate');
      return out.value;
    } finally {
      calloc.free(ir);
      calloc.free(red);
      calloc.free(out);
    }
  }

  static List<double> restoreDataFromWaveletDetailedCoeffs(
    List<double> data,
    int wavelet,
    int decompositionLevel,
    int levelToRestore,
  ) {
    final input = _toDoublePtr(data);
    final out = calloc<Double>(data.length);
    try {
      checkExitCode(
        _bindings.restoreDataFromWaveletDetailedCoeffs(
          input,
          data.length,
          wavelet,
          decompositionLevel,
          levelToRestore,
          out,
        ),
        'Unable to restore data from wavelet detailed coeffs',
      );
      return out.asTypedList(data.length).toList(growable: false);
    } finally {
      calloc.free(input);
      calloc.free(out);
    }
  }

  static List<double> detectPeaksZScore(
    List<double> data, {
    int lag = 5,
    double threshold = 3.5,
    double influence = 0.1,
  }) {
    final input = _toDoublePtr(data);
    final out = calloc<Double>(data.length);
    try {
      checkExitCode(
        _bindings.detectPeaksZScore(input, data.length, lag, threshold, influence, out),
        'Unable to detect peaks with z-score',
      );
      return out.asTypedList(data.length).toList(growable: false);
    } finally {
      calloc.free(input);
      calloc.free(out);
    }
  }

  static IcaResult performIca(List<List<double>> data, int numComponents) {
    final rows = data.length;
    if (rows == 0) {
      throw BrainFlowException('ICA data must not be empty', BrainFlowExitCodes.emptyBufferError);
    }
    final cols = data.first.length;
    final input = _toDoublePtr(_flatten2d(data));

    final w = calloc<Double>(numComponents * numComponents);
    final k = calloc<Double>(numComponents * rows);
    final a = calloc<Double>(rows * numComponents);
    final s = calloc<Double>(numComponents * cols);

    try {
      checkExitCode(
        _bindings.performIca(input, rows, cols, numComponents, w, k, a, s),
        'Unable to perform ICA',
      );
      return IcaResult(
        w: _reshape2d(w.asTypedList(numComponents * numComponents), numComponents, numComponents),
        k: _reshape2d(k.asTypedList(numComponents * rows), numComponents, rows),
        a: _reshape2d(a.asTypedList(rows * numComponents), rows, numComponents),
        s: _reshape2d(s.asTypedList(numComponents * cols), numComponents, cols),
      );
    } finally {
      calloc.free(input);
      calloc.free(w);
      calloc.free(k);
      calloc.free(a);
      calloc.free(s);
    }
  }

  static void writeFile(List<List<double>> data, String fileName, {String fileMode = 'w'}) {
    final rows = data.length;
    if (rows == 0) {
      throw BrainFlowException('Data to write must not be empty', BrainFlowExitCodes.emptyBufferError);
    }
    final cols = data.first.length;
    final flat = _flatten2d(data);
    final cData = _toDoublePtr(flat);
    final cFileName = fileName.toNativeUtf8Alloc();
    final cMode = fileMode.toNativeUtf8Alloc();
    try {
      checkExitCode(_bindings.writeFile(cData, rows, cols, cFileName, cMode), 'Unable to write file');
    } finally {
      calloc.free(cData);
      calloc.free(cFileName);
      calloc.free(cMode);
    }
  }

  static List<List<double>> readFile(String fileName) {
    final cFileName = fileName.toNativeUtf8Alloc();
    final numElements = calloc<Int32>();
    try {
      checkExitCode(_bindings.getNumElementsInFile(cFileName, numElements), 'Unable to get file element count');
      final data = calloc<Double>(numElements.value);
      final rows = calloc<Int32>();
      final cols = calloc<Int32>();
      try {
        checkExitCode(_bindings.readFile(data, rows, cols, cFileName, numElements.value), 'Unable to read file');
        return _reshape2d(data.asTypedList(rows.value * cols.value), rows.value, cols.value);
      } finally {
        calloc.free(data);
        calloc.free(rows);
        calloc.free(cols);
      }
    } finally {
      calloc.free(cFileName);
      calloc.free(numElements);
    }
  }
}

Pointer<Double> _toDoublePtr(List<double> values) {
  final ptr = calloc<Double>(values.length);
  ptr.asTypedList(values.length).setAll(0, values);
  return ptr;
}

void _copyFromPtr(Pointer<Double> ptr, List<double> output) {
  output.setAll(0, ptr.asTypedList(output.length));
}

List<double> _flatten2d(List<List<double>> matrix) {
  final rows = matrix.length;
  final cols = matrix.first.length;
  final output = List<double>.filled(rows * cols, 0.0);
  for (var row = 0; row < rows; row++) {
    if (matrix[row].length != cols) {
      throw BrainFlowException('Non-rectangular matrix is not supported', BrainFlowExitCodes.invalidArgumentsError);
    }
    for (var col = 0; col < cols; col++) {
      output[row * cols + col] = matrix[row][col];
    }
  }
  return output;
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
