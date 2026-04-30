import 'dart:io';

import 'package:brainflow/brainflow.dart';

Future<void> main() async {
  BoardShim.enableDevBoardLogger();

  final board = BoardShim(
    BoardIds.syntheticBoard,
    BrainFlowInputParams(),
  );

  try {
    board.prepareSession();
    board.startStream();
    await Future<void>.delayed(const Duration(seconds: 3));

    final data = board.getCurrentBoardData(256);
    final rows = data.length;
    final cols = rows > 0 ? data.first.length : 0;

    stdout.writeln('Collected matrix shape: ${rows} x ${cols}');
    stdout.writeln('Board version: ${BoardShim.getVersion()}');
  } finally {
    try {
      board.stopStream();
    } catch (_) {}
    try {
      board.releaseSession();
    } catch (_) {}
  }
}
