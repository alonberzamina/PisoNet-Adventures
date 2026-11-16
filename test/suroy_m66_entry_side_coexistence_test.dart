import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 keeps M65 variable entry-side wiring intact', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyReplayEntrySideRuntime().resolve('));
    expect(source, contains('startHex: _entryPlacement.startHex'));
    expect(source, contains("Key('m65_entry_edge_indicator')"));
  });
}
