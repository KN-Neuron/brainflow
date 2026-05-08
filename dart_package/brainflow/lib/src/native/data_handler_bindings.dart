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
    performLowpass = _lib.lookupFunction<FilterNative, FilterDart>('perform_lowpass');
    performHighpass = _lib.lookupFunction<FilterNative, FilterDart>('perform_highpass');
    performBandpass = _lib.lookupFunction<BandFilterNative, BandFilterDart>('perform_bandpass');
    performBandstop = _lib.lookupFunction<BandFilterNative, BandFilterDart>('perform_bandstop');
    removeEnvironmentalNoise = _lib.lookupFunction<RemoveEnvironmentalNoiseNative, RemoveEnvironmentalNoiseDart>('remove_environmental_noise');
    performRollingFilter = _lib.lookupFunction<PerformRollingFilterNative, PerformRollingFilterDart>('perform_rolling_filter');
    performDownsampling = _lib.lookupFunction<PerformDownsamplingNative, PerformDownsamplingDart>('perform_downsampling');
    performWaveletTransform = _lib.lookupFunction<PerformWaveletTransformNative, PerformWaveletTransformDart>('perform_wavelet_transform');
    performInverseWaveletTransform = _lib.lookupFunction<PerformInverseWaveletTransformNative, PerformInverseWaveletTransformDart>('perform_inverse_wavelet_transform');
    performWaveletDenoising = _lib.lookupFunction<PerformWaveletDenoisingNative, PerformWaveletDenoisingDart>('perform_wavelet_denoising');
    getCsp = _lib.lookupFunction<GetCspNative, GetCspDart>('get_csp');
    getWindow = _lib.lookupFunction<GetWindowNative, GetWindowDart>('get_window');
    performFft = _lib.lookupFunction<PerformFftNative, PerformFftDart>('perform_fft');
    performIfft = _lib.lookupFunction<PerformIfftNative, PerformIfftDart>('perform_ifft');
    getNearestPowerOfTwo = _lib.lookupFunction<GetNearestPowerOfTwoNative, GetNearestPowerOfTwoDart>('get_nearest_power_of_two');
    getPsd = _lib.lookupFunction<GetPsdNative, GetPsdDart>('get_psd');
    detrend = _lib.lookupFunction<DetrendNative, DetrendDart>('detrend');
    calcStddev = _lib.lookupFunction<CalcStddevNative, CalcStddevDart>('calc_stddev');
    getPsdWelch = _lib.lookupFunction<GetPsdWelchNative, GetPsdWelchDart>('get_psd_welch');
    getBandPower = _lib.lookupFunction<GetBandPowerNative, GetBandPowerDart>('get_band_power');
    getCustomBandPowers = _lib.lookupFunction<GetCustomBandPowersNative, GetCustomBandPowersDart>('get_custom_band_powers');
    getRailedPercentage = _lib.lookupFunction<GetRailedPercentageNative, GetRailedPercentageDart>('get_railed_percentage');
    getOxygenLevel = _lib.lookupFunction<GetOxygenLevelNative, GetOxygenLevelDart>('get_oxygen_level');
    getHeartRate = _lib.lookupFunction<GetHeartRateNative, GetHeartRateDart>('get_heart_rate');
    restoreDataFromWaveletDetailedCoeffs = _lib.lookupFunction<RestoreDataFromWaveletDetailedCoeffsNative, RestoreDataFromWaveletDetailedCoeffsDart>('restore_data_from_wavelet_detailed_coeffs');
    detectPeaksZScore = _lib.lookupFunction<DetectPeaksZScoreNative, DetectPeaksZScoreDart>('detect_peaks_z_score');
    performIca = _lib.lookupFunction<PerformIcaNative, PerformIcaDart>('perform_ica');

    setLogLevel = _lib.lookupFunction<SetLogLevelNative, SetLogLevelDart>('set_log_level_data_handler');
    setLogFile = _lib.lookupFunction<SetLogFileNative, SetLogFileDart>('set_log_file_data_handler');
    logMessage = _lib.lookupFunction<LogMessageNative, LogMessageDart>('log_message_data_handler');

    writeFile = _lib.lookupFunction<WriteFileNative, WriteFileDart>('write_file');
    readFile = _lib.lookupFunction<ReadFileNative, ReadFileDart>('read_file');
    getNumElementsInFile = _lib.lookupFunction<GetNumElementsInFileNative, GetNumElementsInFileDart>('get_num_elements_in_file');

    getVersion = _lib.lookupFunction<GetVersionNative, GetVersionDart>('get_version_data_handler');
  }

  final DynamicLibrary _lib;

  late final FilterDart performLowpass;
  late final FilterDart performHighpass;
  late final BandFilterDart performBandpass;
  late final BandFilterDart performBandstop;
  late final RemoveEnvironmentalNoiseDart removeEnvironmentalNoise;
  late final PerformRollingFilterDart performRollingFilter;
  late final PerformDownsamplingDart performDownsampling;
  late final PerformWaveletTransformDart performWaveletTransform;
  late final PerformInverseWaveletTransformDart performInverseWaveletTransform;
  late final PerformWaveletDenoisingDart performWaveletDenoising;
  late final GetCspDart getCsp;
  late final GetWindowDart getWindow;
  late final PerformFftDart performFft;
  late final PerformIfftDart performIfft;
  late final GetNearestPowerOfTwoDart getNearestPowerOfTwo;
  late final GetPsdDart getPsd;
  late final DetrendDart detrend;
  late final CalcStddevDart calcStddev;
  late final GetPsdWelchDart getPsdWelch;
  late final GetBandPowerDart getBandPower;
  late final GetCustomBandPowersDart getCustomBandPowers;
  late final GetRailedPercentageDart getRailedPercentage;
  late final GetOxygenLevelDart getOxygenLevel;
  late final GetHeartRateDart getHeartRate;
  late final RestoreDataFromWaveletDetailedCoeffsDart restoreDataFromWaveletDetailedCoeffs;
  late final DetectPeaksZScoreDart detectPeaksZScore;
  late final PerformIcaDart performIca;

  late final SetLogLevelDart setLogLevel;
  late final SetLogFileDart setLogFile;
  late final LogMessageDart logMessage;

  late final WriteFileDart writeFile;
  late final ReadFileDart readFile;
  late final GetNumElementsInFileDart getNumElementsInFile;

  late final GetVersionDart getVersion;
}

typedef FilterNative = Int32 Function(Pointer<Double>, Int32, Int32, Double, Int32, Int32, Double);
typedef FilterDart = int Function(Pointer<Double>, int, int, double, int, int, double);

typedef BandFilterNative = Int32 Function(Pointer<Double>, Int32, Int32, Double, Double, Int32, Int32, Double);
typedef BandFilterDart = int Function(Pointer<Double>, int, int, double, double, int, int, double);

typedef RemoveEnvironmentalNoiseNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32);
typedef RemoveEnvironmentalNoiseDart = int Function(Pointer<Double>, int, int, int);

typedef PerformRollingFilterNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32);
typedef PerformRollingFilterDart = int Function(Pointer<Double>, int, int, int);

typedef PerformDownsamplingNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Pointer<Double>);
typedef PerformDownsamplingDart = int Function(Pointer<Double>, int, int, int, Pointer<Double>);

typedef PerformWaveletTransformNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Pointer<Double>, Pointer<Int32>);
typedef PerformWaveletTransformDart = int Function(Pointer<Double>, int, int, int, int, Pointer<Double>, Pointer<Int32>);

typedef PerformInverseWaveletTransformNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Pointer<Int32>, Pointer<Double>);
typedef PerformInverseWaveletTransformDart = int Function(Pointer<Double>, int, int, int, int, Pointer<Int32>, Pointer<Double>);

typedef PerformWaveletDenoisingNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Int32, Int32, Int32);
typedef PerformWaveletDenoisingDart = int Function(Pointer<Double>, int, int, int, int, int, int, int);

typedef GetCspNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef GetCspDart = int Function(Pointer<Double>, Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>);

typedef GetWindowNative = Int32 Function(Int32, Int32, Pointer<Double>);
typedef GetWindowDart = int Function(int, int, Pointer<Double>);

typedef PerformFftNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef PerformFftDart = int Function(Pointer<Double>, int, int, Pointer<Double>, Pointer<Double>);

typedef PerformIfftNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Pointer<Double>);
typedef PerformIfftDart = int Function(Pointer<Double>, Pointer<Double>, int, Pointer<Double>);

typedef GetNearestPowerOfTwoNative = Int32 Function(Int32, Pointer<Int32>);
typedef GetNearestPowerOfTwoDart = int Function(int, Pointer<Int32>);

typedef GetPsdNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef GetPsdDart = int Function(Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>);

typedef DetrendNative = Int32 Function(Pointer<Double>, Int32, Int32);
typedef DetrendDart = int Function(Pointer<Double>, int, int);

typedef CalcStddevNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>);
typedef CalcStddevDart = int Function(Pointer<Double>, int, int, Pointer<Double>);

typedef GetPsdWelchNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef GetPsdWelchDart = int Function(Pointer<Double>, int, int, int, int, int, Pointer<Double>, Pointer<Double>);

typedef GetBandPowerNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Double, Double, Pointer<Double>);
typedef GetBandPowerDart = int Function(Pointer<Double>, Pointer<Double>, int, double, double, Pointer<Double>);

typedef GetCustomBandPowersNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>, Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>);
typedef GetCustomBandPowersDart = int Function(Pointer<Double>, int, int, Pointer<Double>, Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>);

typedef GetRailedPercentageNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Double>);
typedef GetRailedPercentageDart = int Function(Pointer<Double>, int, int, Pointer<Double>);

typedef GetOxygenLevelNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Int32, Double, Double, Double, Pointer<Double>);
typedef GetOxygenLevelDart = int Function(Pointer<Double>, Pointer<Double>, int, int, double, double, double, Pointer<Double>);

typedef GetHeartRateNative = Int32 Function(Pointer<Double>, Pointer<Double>, Int32, Int32, Int32, Pointer<Double>);
typedef GetHeartRateDart = int Function(Pointer<Double>, Pointer<Double>, int, int, int, Pointer<Double>);

typedef RestoreDataFromWaveletDetailedCoeffsNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Int32, Pointer<Double>);
typedef RestoreDataFromWaveletDetailedCoeffsDart = int Function(Pointer<Double>, int, int, int, int, Pointer<Double>);

typedef DetectPeaksZScoreNative = Int32 Function(Pointer<Double>, Int32, Int32, Double, Double, Pointer<Double>);
typedef DetectPeaksZScoreDart = int Function(Pointer<Double>, int, int, double, double, Pointer<Double>);

typedef PerformIcaNative = Int32 Function(Pointer<Double>, Int32, Int32, Int32, Pointer<Double>, Pointer<Double>, Pointer<Double>, Pointer<Double>);
typedef PerformIcaDart = int Function(Pointer<Double>, int, int, int, Pointer<Double>, Pointer<Double>, Pointer<Double>, Pointer<Double>);

typedef SetLogLevelNative = Int32 Function(Int32);
typedef SetLogLevelDart = int Function(int);

typedef SetLogFileNative = Int32 Function(Pointer<Utf8>);
typedef SetLogFileDart = int Function(Pointer<Utf8>);

typedef LogMessageNative = Int32 Function(Int32, Pointer<Utf8>);
typedef LogMessageDart = int Function(int, Pointer<Utf8>);

typedef WriteFileNative = Int32 Function(Pointer<Double>, Int32, Int32, Pointer<Utf8>, Pointer<Utf8>);
typedef WriteFileDart = int Function(Pointer<Double>, int, int, Pointer<Utf8>, Pointer<Utf8>);

typedef ReadFileNative = Int32 Function(Pointer<Double>, Pointer<Int32>, Pointer<Int32>, Pointer<Utf8>, Int32);
typedef ReadFileDart = int Function(Pointer<Double>, Pointer<Int32>, Pointer<Int32>, Pointer<Utf8>, int);

typedef GetNumElementsInFileNative = Int32 Function(Pointer<Utf8>, Pointer<Int32>);
typedef GetNumElementsInFileDart = int Function(Pointer<Utf8>, Pointer<Int32>);

typedef GetVersionNative = Int32 Function(Pointer<Uint8>, Pointer<Int32>, Int32);
typedef GetVersionDart = int Function(Pointer<Uint8>, Pointer<Int32>, int);
