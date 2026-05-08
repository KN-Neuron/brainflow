# brainflow (Dart)

Dart FFI bindings for BrainFlow with high-level wrappers for:

- `BoardShim`
- `DataFilter`
- `MLModel`

## Requirements

- Dart SDK 3.2+
- Compiled BrainFlow native libraries on your platform

## Library loading

By default, the package loads:

- macOS: `libBoardController.dylib`, `libDataHandler.dylib`, `libMLModule.dylib`
- Linux: `libBoardController.so`, `libDataHandler.so`, `libMLModule.so`
- Windows: `BoardController.dll`, `DataHandler.dll`, `MLModule.dll`

You can override with env vars:

- `BRAINFLOW_BOARD_CONTROLLER_LIB_PATH`
- `BRAINFLOW_DATA_HANDLER_LIB_PATH`
- `BRAINFLOW_ML_MODULE_LIB_PATH`
- `BRAINFLOW_LIB_DIR` (common directory)

## Install

```bash
dart pub get
```

## Run example

```bash
dart run example/synthetic_board.dart
```

## Minimal usage

```dart
import 'package:brainflow/brainflow.dart';

void main() {
  final board = BoardShim(BoardIds.syntheticBoard, BrainFlowInputParams());
  board.prepareSession();
  board.startStream();
  final data = board.getCurrentBoardData(128);
  board.stopStream();
  board.releaseSession();

  print('rows=${data.length}, cols=${data.first.length}');
}
```

## Testing Parity

The Dart package follows the same testing pattern as the other BrainFlow bindings: keep a small pure-language test surface for serialization and constants, then rely on the native examples for end-to-end board access.

- Python: `python_package/examples/tests/serialization.py` exercises `BoardShim` and `DataFilter.write_file/read_file`.
- Java: `java_package/brainflow/src/main/java/brainflow/examples/Serialization.java` does the same flow.
- C++: `cpp_package/examples/signal_processing/src/serialization.cpp` mirrors the same board-to-file round trip.
- Matlab: `matlab_package/brainflow/BoardShim.m` exposes the same getters, with 1-based channel index adjustments in the wrapper.
- Dart: `test/models_test.dart` and `test/parity_test.dart` verify JSON serialization and BrainFlow constant parity without needing a native board attached.

The Dart example `example/synthetic_board.dart` is the closest equivalent to the native serialization demos in the other bindings.
