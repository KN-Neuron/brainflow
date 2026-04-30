abstract final class LogLevels {
  static const int levelTrace = 0;
  static const int levelDebug = 1;
  static const int levelInfo = 2;
  static const int levelWarn = 3;
  static const int levelError = 4;
  static const int levelCritical = 5;
  static const int levelOff = 6;
}

abstract final class BrainFlowPresets {
  static const int defaultPreset = 0;
  static const int auxiliaryPreset = 1;
  static const int ancillaryPreset = 2;
}

abstract final class IpProtocolTypes {
  static const int noIpProtocol = 0;
  static const int udp = 1;
  static const int tcp = 2;
}

abstract final class BoardIds {
  static const int noBoard = -100;
  static const int playbackFileBoard = -3;
  static const int streamingBoard = -2;
  static const int syntheticBoard = -1;
  static const int cytonBoard = 0;
  static const int ganglionBoard = 1;
  static const int cytonDaisyBoard = 2;
  static const int galeaBoard = 3;
  static const int ganglionWifiBoard = 4;
  static const int cytonWifiBoard = 5;
  static const int cytonDaisyWifiBoard = 6;
  static const int brainbitBoard = 7;
  static const int unicornBoard = 8;
  static const int callibriEegBoard = 9;
  static const int callibriEmgBoard = 10;
  static const int callibriEcgBoard = 11;
  static const int notion1Board = 13;
  static const int notion2Board = 14;
  static const int gforceProBoard = 16;
  static const int freeeeg32Board = 17;
  static const int brainbitBledBoard = 18;
  static const int gforceDualBoard = 19;
  static const int museSBledBoard = 21;
  static const int muse2BledBoard = 22;
  static const int crownBoard = 23;
  static const int antNeuroEe410Board = 24;
  static const int antNeuroEe411Board = 25;
  static const int antNeuroEe430Board = 26;
  static const int antNeuroEe211Board = 27;
  static const int antNeuroEe212Board = 28;
  static const int antNeuroEe213Board = 29;
  static const int antNeuroEe214Board = 30;
  static const int antNeuroEe215Board = 31;
  static const int antNeuroEe221Board = 32;
  static const int antNeuroEe222Board = 33;
  static const int antNeuroEe223Board = 34;
  static const int antNeuroEe224Board = 35;
  static const int antNeuroEe225Board = 36;
  static const int enophoneBoard = 37;
  static const int muse2Board = 38;
  static const int museSBoard = 39;
  static const int brainaliveBoard = 40;
  static const int muse2016Board = 41;
  static const int muse2016BledBoard = 42;
  static const int explore4ChanBoard = 44;
  static const int explore8ChanBoard = 45;
  static const int ganglionNativeBoard = 46;
  static const int emotibitBoard = 47;
  static const int ntlWifiBoard = 50;
  static const int antNeuroEe511Board = 51;
  static const int freeeeg128Board = 52;
  static const int aavaaV3Board = 53;
  static const int explorePlus8ChanBoard = 54;
  static const int explorePlus32ChanBoard = 55;
  static const int pieegBoard = 56;
  static const int neuropawnKnightBoard = 57;
  static const int synchroniTrio3ChannelsBoard = 58;
  static const int synchroniOcto8ChannelsBoard = 59;
  static const int ob50008ChannelsBoard = 60;
  static const int synchroniPento8ChannelsBoard = 61;
  static const int synchroniUno1ChannelsBoard = 62;
  static const int ob300024ChannelsBoard = 63;
  static const int biolistenerBoard = 64;
  static const int ironbci32Board = 65;
  static const int neuropawnKnightBoardImu = 66;
  static const int museSAnthenaBoard = 67;
}

abstract final class FilterTypes {
  static const int butterworth = 0;
  static const int chebyshevType1 = 1;
  static const int bessel = 2;
  static const int butterworthZeroPhase = 3;
  static const int chebyshevType1ZeroPhase = 4;
  static const int besselZeroPhase = 5;
}

abstract final class AggOperations {
  static const int mean = 0;
  static const int median = 1;
  static const int each = 2;
}

abstract final class WindowOperations {
  static const int noWindow = 0;
  static const int hanning = 1;
  static const int hamming = 2;
  static const int blackmanHarris = 3;
}

abstract final class DetrendOperations {
  static const int noDetrend = 0;
  static const int constant = 1;
  static const int linear = 2;
}

abstract final class NoiseTypes {
  static const int fifty = 0;
  static const int sixty = 1;
  static const int fiftyAndSixty = 2;
}

abstract final class WaveletDenoisingTypes {
  static const int visushrink = 0;
  static const int sureshrink = 1;
}

abstract final class ThresholdTypes {
  static const int soft = 0;
  static const int hard = 1;
}

abstract final class WaveletExtensionTypes {
  static const int symmetric = 0;
  static const int periodic = 1;
}

abstract final class NoiseEstimationLevelTypes {
  static const int firstLevel = 0;
  static const int allLevels = 1;
}

abstract final class BrainFlowMetrics {
  static const int mindfulness = 0;
  static const int restfulness = 1;
  static const int userDefined = 2;
}

abstract final class BrainFlowClassifiers {
  static const int defaultClassifier = 0;
  static const int dynLibClassifier = 1;
  static const int onnxClassifier = 2;
}
