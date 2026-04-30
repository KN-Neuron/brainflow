# Dart package

This folder contains the BrainFlow Dart binding package.

## Location

- `brainflow/` - publishable Dart package with FFI bindings.

## Quick start

```bash
cd dart_package/brainflow
dart pub get
dart run example/synthetic_board.dart
```

Set `BRAINFLOW_LIB_DIR` (or per-library env vars in the package README) if your shared libraries are not discoverable by dynamic linker.
