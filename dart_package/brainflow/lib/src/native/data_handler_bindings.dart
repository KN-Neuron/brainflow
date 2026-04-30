import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'brainflow_library.dart';

final class DataHandlerBindings {
  DataHandlerBindings()
      : _lib = openBrainFlowLibrary(
          envVar: 'BRAINFLOW_DATA_HANDLER_LIB_PATH',
          macosName: 'libDataHandler.dylib',
          linuxName: 'libDataHandler.so',
          windowsName: 'DataHandler.dll',
        ) {
    performLowpass = _lib.lookupFunction<_FilterNative, _FilterDart>('perform_lowpass');
    performHighpass = _lib.lookupFunction<_FilterNative, _FilterDart>('perform_highpass');
    performBandpass = _lib.lookupFunction<_BandFilterNative, _BandFilterDart>('perform_bandpass');
    performBandstop = _lib.lookupFunction<_BandFilterNative, _BandFilterDart>('perform_bandstop');
    removeEnvironmentalNoise = _lib.lookupFunction<_RemoveEnvironmentalNoiseNative, _RemoveEnvironmentalNoiseDart>('remove_environmental_noise');
    performRollingFilter = _lib.lookupFunction<_PerformRollingFilterNative, _PerformRollingFilterDart>('perform_rolling_filter');
    performDownsampling = _lib.lookupFunction<_PerformDownsamplingNative, _PerformDownsamplingDart>('perform_downsampling');
    performWaveletTransform = _lib.lookupFunction<_PerformWaveletTransformNative, _PerformWaveletTransformDart>('perform_wavelet_transform');
    performInverseWaveletTransform = _lib.lookupFunction<_PerformInverseWaveletTransformNative, _PerformInverseWaveletTransformDart>('perform_inverse_wavelet_transform');
    performWaveletDenoising = _lib.lookupFunction<_PerformWaveletDenoisingNative, _PerformWaveletDenoisingDart>('perform_wavelet_denoising');
    getCsp = _lib.lookupFunction<_GetCspNative, _GetCspDart>('get_csp');
    getWindow = _lib.lookupFunction<_GetWindowNative, _GetWindowDart>('get_window');
    performFft = _lib.lookupFunction<_PerformFftNative, _PerformFftDart>('perform_fft');
    performIfft = _lib.lookupFunction<_PerformIfftNative, _PerformIfftDart>('perform_ifft');
    getNearestPowerOfTwo = _lib.lookupFunction<_GetNearestPowerOfTwoNative, _GetNearestPowerOfTwoDart>('get_nearest_power_of_two');
    getPsd = _lib.lookupFunction<_GetPsdNative, _GetPsdDart>('get_psd');
    detrend = _lib.lookupFunction<_DetrendNative, _DetrendDart>('detrend');
    calcStddev = _lib.lookupFunction<_CalcStddevNative, _CalcStddevDart>('calc_stddev');
    getPsdWelch = _lib.lookupFunction<_GetPsdWelchNative, _GetPsdWelchDart>('get_psd_welch');
    getBandPower = _lib.lookupFunction<_GetBandPowerNative, _GetBandPowerDart>('get_band_power');
    getCustomBandPowers = _lib.lookupFunction<_GetCustomBandPowersNative, _GetCustomBandPowersDart>('get_custom_band_powers');
    getRailedPercentage = _lib.lookupFunction<_GetRailedPercentageNative, _GetRailedPercentageDart>('get_railed_percentage');
    getOxygenLevel = _lib.lookupFunction<_GetOxygenLevelNative, _GetOxygenLevelDart>('get_oxygen_level');
    getHeartRate = _lib.lookupFunction<_GetHeartRateNative, _GetHeartRateDart>('get_heart_rate');
    restoreDataFromWaveletDetailedCoeffs = _lib.lookupFunction<_RestoreDataFromWaveletDetailedCoeffsNative, _RestoreDataFromWaveletDetailedCoeffsDart>('restore_data_from_wavelet_detailed_coeffs');
    detectPeaksZScore = _lib.lookupFunction<_DetectPeaksZScoreNative, _DetectPeaksZScoreDart>('detect_peaks_z_score');
    performIca = _lib.lookupFunction<_PerformIcaNative, _PerformIcaDart>('perform_ica');

    setLogLevel = _lib.lookupFunction<_SetLogLevelNative, _SetLogLevelDart>('set_log_level_data_handler');
    setLogFile = _lib.lookupFunction<_SetLogFileNative, _SetLogFileDart>('set_log_file_data_handler');
    logMessage = _lib.lookupFunction<_LogMessageNative, _LogMessageDart>('log_message_data_handler');

    writeFile = _lib.lookupFunction<_WriteFileNative, _WriteFileDart>('write_file');
    readFile = _lib.lookupFunction<_ReadFileNative, _ReadFileDart>('read_file');
    getNumElementsInFile = _lib.lookupFunction<_GetNumElementsInFileNative, _GetNumElementsInFileDart>('get_num_elements_in_file');

    getVersion = _lib.lookupFunction<_GetVersionNative, _GetVersionDart>('get_version_data_handler');
  }

  final DynamicLibrary _lib;

  late final _FilterDart performLowpass;
  late final _FilterDart performHighpass;
  late final _BandFilterDart performBandpass;
  late final _BandFilterDart performBandstop;
  late final _RemoveEnvironmentalNoiseDart removeEnvironmentalNoise;
  late final _PerformRollingFilterDart performRollingFilter;
  late final _PerformDownsamplingDart performDownsampling;
  late final _PerformWaveletTransformDart performWaveletTransform;
  late final _PerformInverseWaveletTransformDart performInverseWaveletTransform;
  late final _PerformWaveletDenoisingDart performWaveletDenoising;
  late final _GetCspDart getCsp;
  late final _GetWindowDart getWindow;
  late final _PerformFftDart performFft;
  late final _PerformIfftDart performIfft;
  late final _GetNearestPowerOfTwoDart getNearestPowerOfTwo;
  late final _GetPsdDart getPsd;
  late final _DetrendDart detrend;
  late final _CalcStddevDart calcStddev;
  late final _GetPsdWelchDart getPsdWelch;
  late final _GetBandPowerDart getBandPower;
  late final _GetCustomBandPowersDart getCustomBandPowers;
  late final _GetRailedPercentageDart getRailedPercentage;
  late final _GetOxygenLevelDart getOxygenLevel;
  late final _GetHeartRateDart getHeartRate;
  late final _RestoreDataFromWaveletDetailedCoeffsDart restoreDataFromWaveletDetailedCoeffs;
  late final _DetectPeaksZScoreDart detectPeaksZScore;
  late final _PerformIcaDart performIca;

  late final _SetLogLevelDart setLogLevel;
  late final _SetLogFileDart setLogFile;
  late final _LogMessageDart logMessage;

  late final _WriteFileDart writeFile;
  late final _ReadFileDart readFile;
  late final _GetNumElementsInFileDart getNumElementsInFile;

  late final _GetVersionDart getVersion;
}

typedef _FilterNative = Int32 Function(Pointer<Double>, Int32, Int32, Double, Int32, Int32, Double);
typedef _FilterDart = int Function(Pointer<Double>, int, int, double, int, int, double);

typedef _BandFilterNative = Int32 Function(Pointer<Double>, Int32, Int32, Double, Double, Int32, Int32, Double);
typedef _BandFilterDart = int Function(Pointer<Double>, int, int, double, double, int, int, double);

typedef _RemoveEnvironmentalNoiseNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32);
typedef _RemoveEnvironmentalNoiseDart = int Function(Pointer<Double>, int, int, int);

typedef _PerformRollingFilterNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32);
typedef _PerformRollingFilterDart = int Function(Pointer<Double>, int, int, int);

typedef _PerformDownsamplingNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Pointer<Double>);
typedef _PerformDownsamplingDart = int Function(Pointer<Double>, int, int, int, Pointer<Double>);

typedef _PerformWaveletTransformNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Pointer<Double>, Pointer<Int32>);
typedef _PerformWaveletTransformDart = int Function(Pointer<Double>, int, int, int, int, Pointer<Double>, Pointer<Int32>);

typedef _PerformInverseWaveletTransformNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Pointer<Int32>, Pointer<Double>);
typedef _PerformInverseWaveletTransformDart = int Function(Pointer<Double>, int, int, int, int, Pointer<Int32>, Pointer<Double>);

typedef _PerformWaveletDenoisingNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Int32, Int32, Int32);
typedef _PerformWaveletDenoisingDart = int Function(Pointer<Double>, int, int, int, int, int, int, int);

typedef _GetCspNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef _GetCspDart = int Function(Pointer<Double>, Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>);

typedef _GetWindowNative = Int32 Function(Int32, Int32, Pointer<Double>);
typedef _GetWindowDart = int Function(int, int, Pointer<Double>);

typedef _PerformFftNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef _PerformFftDart = int Function(Pointer<Double>, int, int, Pointer<Double>, Pointer<Double>);

typedef _PerformIfftNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Pointer<Double>);
typedef _PerformIfftDart = int Function(Pointer<Double>, Pointer<Double>, int, Pointer<Double>);

typedef _GetNearestPowerOfTwoNative = Int32 Function(Int32, Pointer<Int32>);
typedef _GetNearestPowerOfTwoDart = int Function(int, Pointer<Int32>);

typedef _GetPsdNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef _GetPsdDart = int Function(Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>);

typedef _DetrendNative = Int32 Function(Pointer<Double>, Int32, Int32);
typedef _DetrendDart = int Function(Pointer<Double>, int, int);

typedef _CalcStddevNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>);
typedef _CalcStddevDart = int Function(Pointer<Double>, int, int, Pointer<Double>);

typedef _GetPsdWelchNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef _GetPsdWelchDart = int Function(Pointer<Double>, int, int, int, int, int, Pointer<Double>, Pointer<Double>);

typedef _GetBandPowerNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Double, Double, Pointer<Double>);
typedef _GetBandPowerDart = int Function(Pointer<Double>, Pointer<Double>, int, double, double, Pointer<Double>);

typedef _GetCustomBandPowersNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>, Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef _GetCustomBandPowersDart = int Function(Pointer<Double>, int, int, Pointer<Double>, Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>);

typedef _GetRailedPercentageNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>);
typedef _GetRailedPercentageDart = int Function(Pointer<Double>, int, int, Pointer<Double>);

typedef _GetOxygenLevelNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Int32, Double, Double, Double, Pointer<Double>);
typedef _GetOxygenLevelDart = int Function(Pointer<Double>, Pointer<Double>, int, int, double, double, double, Pointer<Double>);

typedef _GetHeartRateNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Int32, Int32, Pointer<Double>);
typedef _GetHeartRateDart = int Function(Pointer<Double>, Pointer<Double>, int, int, int, Pointer<Double>);

typedef _RestoreDataFromWaveletDetailedCoeffsNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Pointer<Double>);
typedef _RestoreDataFromWaveletDetailedCoeffsDart = int Function(Pointer<Double>, int, int, int, int, Pointer<Double>);

typedef _DetectPeaksZScoreNative = Int32 Function(Pointer<Double>, Int32, Int32, Double, Double, Pointer<Double>);
typedef _DetectPeaksZScoreDart = int Function(Pointer<Double>, int, int, double, double, Pointer<Double>);

typedef _PerformIcaNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>, Pointer<Double>, Pointer<Double>);
typedef _PerformIcaDart = int Function(Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>, Pointer<Double>, Pointer<Double>);

typedef _SetLogLevelNative = Int32 Function(Int32);
typedef _SetLogLevelDart = int Function(int);

typedef _SetLogFileNative = Int32 Function(Pointer<Utf8>);
typedef _SetLogFileDart = int Function(Pointer<Utf8>);

typedef _LogMessageNative = Int32 Function(Int32, Pointer<Utf8>);
typedef _LogMessageDart = int Function(int, Pointer<Utf8>);

typedef _WriteFileNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Utf8>, Pointer<Utf8>);
typedef _WriteFileDart = int Function(Pointer<Double>, int, int, Pointer<Utf8>, Pointer<Utf8>);

typedef _ReadFileNative = Int32 Function(Pointer<Double>, Pointer<Int32>, Pointer<Int32>, Pointer<Utf8>, Int32);
typedef _ReadFileDart = int Function(Pointer<Double>, Pointer<Int32>, Pointer<Int32>, Pointer<Utf8>, int);

typedef _GetNumElementsInFileNative = Int32 Function(Pointer<Utf8>, Pointer<Int32>);
typedef _GetNumElementsInFileDart = int Function(Pointer<Utf8>, Pointer<Int32>);

typedef _GetVersionNative = Int32 Function(Pointer<Uint8>, Pointer<Int32>, Int32);
typedef _GetVersionDart = int Function(Pointer<Uint8>, Pointer<Int32>, int);
