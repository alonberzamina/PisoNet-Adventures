import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 Replay exposes exact-hex terrain target runtime', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('isTerrainHexTargetSkill'));
    expect(source, contains('legalSkillTargetHexes'));
    expect(source, contains('useSkillAtHex'));
    expect(source, contains('SuroyReplaySkillId.kapreUsok'));
    expect(source, contains('SuroyReplaySkillId.duwendePunso'));
    expect(source, contains('SuroyReplaySkillId.sirenaFlashFlood'));
  });
}
