import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 terrain skills can resolve from an exact hex without a GABA target', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    final start = source.indexOf('SuroyReplayCourtState useSkillAtHex(');
    final end = source.indexOf('SuroyReplayCourtState useSkill(', start);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final block = source.substring(start, end);

    expect(block, contains('targetHex: targetHex'));
    expect(block.contains('selectedEnemyId'), isFalse);
    expect(block, contains('SuroyKapreSkillRuntime().useUsok'));
    expect(block, contains('SuroyDuwendeSkillRuntime().usePunso'));
    expect(block, contains('SuroySirenaSkillRuntime().useFlashFlood'));
  });
}
