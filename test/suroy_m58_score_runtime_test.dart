import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_score.dart';

void main() {
  test('M58 score rewards key, waves, eliminations and completion explicitly', () {
    const runtime = SuroyReplayRuntime();
    const scorer = SuroyReplayScoreRuntime();
    var run = runtime.beginLostKey(seed: 2);

    final initial = scorer.calculate(run);
    expect(initial.total, 100);

    final firstEnemy = run.pveState.activeEnemies.first.runtimeId;
    run = runtime.defeatEnemy(session: run, enemyId: firstEnemy).session;
    expect(scorer.calculate(run).eliminationBonus, 50);

    final keyHex = run.objectiveState.itemHexes['lost_key']!;
    run = runtime.searchAtHex(
      session: run,
      hex: keyHex,
      carrierBeingId: 'carrier',
    ).session;
    expect(scorer.calculate(run).keyBonus, 250);

    run = runtime.reachExtraction(
      session: run,
      hex: 27,
      carrierBeingId: 'carrier',
    ).session;
    expect(scorer.calculate(run).objectiveBonus, 1000);
  });
}
