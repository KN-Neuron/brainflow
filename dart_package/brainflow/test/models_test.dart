import 'package:brainflow/brainflow.dart';
import 'package:test/test.dart';

void main() {
  test('BrainFlowInputParams JSON keys', () {
    final json = BrainFlowInputParams(serialPort: '/dev/ttyUSB0').toJson();
    expect(json.contains('serial_port'), isTrue);
    expect(json.contains('/dev/ttyUSB0'), isTrue);
  });

  test('BrainFlowModelParams defaults', () {
    final params = BrainFlowModelParams(
      metric: BrainFlowMetrics.mindfulness,
      classifier: BrainFlowClassifiers.defaultClassifier,
    );
    expect(params.maxArraySize, 8192);
  });
}
