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
