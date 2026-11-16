import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';

const _progression = SuroyBook1BiringanManananggalProgression();
const _bossId = SuroyBook1BiringanManananggalProgression.runtimeId;

({SuroyPveRuntimeState pve, SuroyObjectivePressureState pressure, SuroyObjectiveState objective})
    _clearedWaves() {
  var pve = const SuroyPveRuntimeState();
  var pressure = const SuroyObjectivePressureState();
  var objective = const SuroyStoryObjectiveRuntimeController().begin(
    SuroyBook1EndgameBiringanProfile.objective,
  );
  for (var sequence = 1; sequence <= 3; sequence++) {
    final step = const SuroyStoryObjectiveRuntimeController().completeHoldCombatRound(
      definition: SuroyBook1EndgameBiringanProfile.objective, state: objective,
      completedCombatRound: sequence, currentHex: 15,
    );
    final emitted = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameBiringanProfile.pressure, state: pressure,
      trigger: step.pressureTrigger!, progressSequence: step.pressureSequence,
    );
    final spawned = const SuroyStoryGabaSpawnRuntime().applyDirective(
      state: pve, directive: emitted.directives.single,
      spawnCandidates: <int>[0, 2, 4, 25, 27, 29], seed: sequence,
    );
    expect(spawned.spawned, hasLength(2));
    pve = spawned.state;
    for (final enemy in spawned.spawned) {
      pve = const SuroyPveRuntime().defeatEnemy(pve, enemy.runtimeId);
    }
    pressure = emitted.state;
    objective = step.state;
  }
  return (pve: pve, pressure: pressure, objective: objective);
}

void main() {
  test('only completed and cleared authored Biringan waves admit the separate boss', () {
    final reached = _clearedWaves();
    final party = const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(
      const SuroyPlayerPartyState(),
    );
    for (final phase in SuroyBook1EndgamePhase.values) {
      expect(_progression.canEnter(
        phase: phase, objective: reached.objective, pressure: reached.pressure,
        pve: reached.pve, party: party,
      ), phase == SuroyBook1EndgamePhase.ch16BiringanArrival ||
          phase == SuroyBook1EndgamePhase.ch16BiringanHoldGround);
    }
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      objective: reached.objective.copyWith(heldRounds: 2),
      pressure: reached.pressure, pve: reached.pve, party: party,
    ), isFalse);
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      objective: reached.objective, pressure: const SuroyObjectivePressureState(),
      pve: reached.pve, party: party,
    ), isFalse);
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      objective: reached.objective, pressure: reached.pressure,
      pve: SuroyPveRuntimeState(enemies: reached.pve.enemies, waves: reached.pve.waves),
      party: party,
    ), isFalse);
    final aswang = party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.aswang);
    final occupied = const SuroyPlayerPartyRuntime().move(
      state: party, runtimeId: aswang.runtimeId, destinationHex: 28,
    );
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      objective: reached.objective, pressure: reached.pressure,
      pve: reached.pve, party: occupied,
    ), isFalse);
    expect(_progression.spawn(pve: reached.pve, party: occupied), same(reached.pve));
    final defeated = const SuroyPlayerPartyRuntime().applyDamage(
      state: party, runtimeId: aswang.runtimeId, damage: aswang.hp,
    );
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      objective: reached.objective, pressure: reached.pressure,
      pve: reached.pve, party: defeated,
    ), isFalse);
  });

  test('spawn preserves waves and IDs; defeated boss never remanifests', () {
    final reached = _clearedWaves();
    final party = const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(
      const SuroyPlayerPartyState(),
    );
    final spawned = _progression.spawn(pve: reached.pve, party: party);
    final boss = spawned.book1Bosses[_bossId]!;
    expect(boss.boss, SuroyBook1EndgameBoss.manananggal);
    expect(boss.hex, SuroyBook1EndgameBiringanProfile.hiddenBossHex);
    expect(boss.maxHp, 45 * 2);
    expect(spawned.enemies, reached.pve.enemies);
    expect(spawned.waves, reached.pve.waves);
    expect(spawned.nextRuntimeOrdinal, reached.pve.nextRuntimeOrdinal);
    expect(_progression.spawn(pve: spawned, party: party), same(spawned));
    final dead = const SuroyPveRuntime().damageBook1Boss(
      state: spawned, runtimeId: _bossId, damage: boss.maxHp,
    );
    expect(_progression.spawn(pve: dead, party: party), same(dead));
    expect(dead.book1Bosses[_bossId]!.hp, 0);
    expect(dead.book1Bosses[_bossId]!.isDefeated, isTrue);
  });

}
