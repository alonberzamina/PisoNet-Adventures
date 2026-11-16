import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 spawned replay GABA retain modifier metadata for M57 runtime', () {
    final run = const SuroyReplayRuntime().beginLostKey(seed: 4);

    final veiled = run.pveState.activeEnemies
        .where((enemy) => enemy.modifiers.contains(SuroyGabaModifier.veiled));
    expect(veiled, isNotEmpty);
  });
}
