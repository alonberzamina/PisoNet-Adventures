import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M35 allied melee Being cannot hit distant GABA', () {
    final party = const SuroyPlayerPartyRuntime().manifest(
      state: const SuroyPlayerPartyState(),
      kind: SuroyPlayerBeingKind.aswang,
      hex: 0,
    );
    final attacker = party.activeBeings.single;

    const directive = SuroyObjectivePressureDirective(
      waveId: 'm35.range',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.duwende,
          count: 1,
        ),
      ],
    );

    final spawned = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[29],
      seed: 1,
    );
    final target = spawned.spawned.single;

    final result = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: attacker,
      pveState: spawned.state,
      targetId: target.runtimeId,
    );

    expect(result.kind, SuroyPveCombatActionKind.invalidTarget);
    expect(result.pveState.enemies[target.runtimeId]!.hp, target.hp);
  });
}
