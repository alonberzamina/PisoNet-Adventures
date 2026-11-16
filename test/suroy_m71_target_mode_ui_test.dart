import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 Replay Court has exact-hex target mode, telegraph, and cancel', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m71_skill_target_mode')"));
    expect(source, contains("Key('m71_cancel_skill_target')"));
    expect(source, contains('SELECT A HIGHLIGHTED EXACT HEX'));
    expect(source, contains('_legalSkillTargetHexes.contains(hex)'));
    expect(source, contains('skillTargetLegal'));
    expect(source, contains('_tapCourtHex(court, enemy.hex)'));
  });
}
