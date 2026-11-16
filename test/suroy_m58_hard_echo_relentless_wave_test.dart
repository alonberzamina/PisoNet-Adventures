import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 Hard item pickup emits Echo Relentless replay hunter', () {
    const runtime = SuroyReplayRuntime();
    var run = runtime.beginLostKey(
      seed: 12,
      difficulty: SuroyEncounterDifficulty.hard,
    );
    final keyHex = run.objectiveState.itemHexes['lost_key']!;
    run = runtime.searchAtHex(
      session: run,
      hex: keyHex,
      carrierBeingId: 'carrier',
    ).session;

    expect(run.pressureState.emittedWaveIds, contains('lost_key.hard_echo'));
    final echo = run.pveState.enemies.values.where(
      (enemy) =>
          enemy.modifiers.contains(SuroyGabaModifier.echo) &&
          enemy.modifiers.contains(SuroyGabaModifier.relentless),
    );
    expect(echo, isNotEmpty);
  });
}
