import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M65 production Replay tray spawns at resolved entry edge', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyReplayEntrySideRuntime().resolve('));
    expect(source, contains('startHex: _entryPlacement.startHex'));
    expect(source, isNot(contains('startHex: 14')));
  });
}
