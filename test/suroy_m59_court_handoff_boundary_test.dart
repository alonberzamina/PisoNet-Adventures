import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M60 replaces the M59 boundary with dedicated Replay Court handoff', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyReplayCourtScreen(initialSession: session)'));
    expect(source, contains("Key('m60_enter_replay_court')"));
    expect(source.contains('SuroyAdventureHexMapScreen('), isFalse);
  });
}
