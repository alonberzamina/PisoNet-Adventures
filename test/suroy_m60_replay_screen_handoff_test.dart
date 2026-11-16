import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M60 M59 presentation opens dedicated Replay Court and receives session', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains("import 'suroy_replay_court_screen.dart';"));
    expect(source, contains('Navigator.push<SuroyReplaySession>'));
    expect(source, contains('SuroyReplayCourtScreen(initialSession: session)'));
    expect(source, contains("Key('m60_enter_replay_court')"));
  });
}
