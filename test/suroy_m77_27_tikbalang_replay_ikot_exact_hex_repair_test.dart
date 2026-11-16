import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.27 Replay catalog no longer enemy-locks Tikbalang Ikot-Ikot', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_skill_runtime.dart',
    ).readAsStringSync();

    final start = source.indexOf(
      'id: SuroyReplaySkillId.tikbalangIkotIkot,',
    );
    expect(start, isNonNegative);
    final end = source.indexOf('),', start);
    expect(end, greaterThan(start));
    final definition = source.substring(start, end);

    expect(definition, contains("label: 'IKOT-IKOT'"));
    expect(definition, isNot(contains('requiresEnemyTarget: true')));
  });

  test('M77.27 Replay routes Ikot-Ikot through exact-hex target runtime', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'SuroyReplaySkillId.tikbalangIkotIkot ||\n'
        '        SuroyReplaySkillId.kapreUsok ||',
      ),
    );
    expect(
      source,
      contains('SuroyTikbalangSkillRuntime().useIkotIkotAtHex('),
    );
    expect(source, contains('targetHex: targetHex'));
    expect(
      source,
      contains('IKOT-IKOT requires a highlighted exact-hex target.'),
    );
  });

  test('M77.27 active Replay Ikot-Ikot path cannot silently enemy-fallback', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    final useSkillStart = source.indexOf(
      'SuroyReplayCourtState useSkill(\n',
    );
    expect(useSkillStart, isNonNegative);
    final ikotStart = source.indexOf(
      'case SuroyReplaySkillId.tikbalangIkotIkot:',
      useSkillStart,
    );
    final hagisStart = source.indexOf(
      'case SuroyReplaySkillId.tikbalangHagisSanga:',
      ikotStart,
    );
    expect(ikotStart, isNonNegative);
    expect(hagisStart, greaterThan(ikotStart));
    final block = source.substring(ikotStart, hagisStart);

    expect(block, isNot(contains('useIkotIkot(')));
    expect(block, isNot(contains('targetId: targetId')));
    expect(block, contains('highlighted exact-hex target'));
  });
}
