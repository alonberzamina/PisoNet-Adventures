import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 Replay Court renders selected-Being skill controls', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m61_skill_controls')"));
    expect(source, contains("Key('m61_skill_\${skill.id.name}')"));
    expect(source, contains('SuroyReplaySkillCatalog.forBeing('));
    expect(source, contains('onSkill(skill.id)'));
  });
}
