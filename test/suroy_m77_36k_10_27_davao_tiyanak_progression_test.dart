import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_davao_tiyanak_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_story_gaba_spawn_runtime.dart';

const _progression = SuroyBook1DavaoTiyanakProgression();
const _bossId = SuroyBook1DavaoTiyanakProgression.runtimeId;
const _engine = SuroyPveEnemyTurnEngine(rules: SuroyDulaPveCombatRules());
final _hexes = List<int>.generate(30, (i) => i);

({SuroyPveRuntimeState pve, SuroyObjectivePressureState pressure, SuroyObjectiveState objective})
    _clearedWaves() {
  var pve = const SuroyPveRuntimeState();
  var pressure = const SuroyObjectivePressureState();
  var objective = const SuroyStoryObjectiveRuntimeController().begin(
    SuroyBook1EndgameDavaoProfile.objective,
  );
  for (var sequence = 1; sequence <= 3; sequence++) {
    final step = const SuroyStoryObjectiveRuntimeController().completeHoldCombatRound(
      definition: SuroyBook1EndgameDavaoProfile.objective, state: objective,
      completedCombatRound: sequence, currentHex: 15,
    );
    final emitted = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1EndgameDavaoProfile.pressure, state: pressure,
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

Object _actions(SuroyPveEnemyTurnResult result) => <Object?>[
  for (final action in result.actions)
    <Object?>[action.enemyId, action.kind.name, action.fromHex, action.toHex,
      action.damage, action.targetBeingId, action.attackId],
];

void main() {
  test('only completed and cleared authored Davao waves admit the separate boss', () {
    final reached = _clearedWaves();
    final party = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(
      const SuroyPlayerPartyState(),
    );
    for (final phase in SuroyBook1EndgamePhase.values) {
      expect(_progression.canEnter(
        phase: phase, objective: reached.objective, pressure: reached.pressure,
        pve: reached.pve, party: party,
      ), phase == SuroyBook1EndgamePhase.ch16DavaoArrival ||
          phase == SuroyBook1EndgamePhase.ch16DavaoHoldGround);
    }
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      objective: reached.objective.copyWith(heldRounds: 2),
      pressure: reached.pressure, pve: reached.pve, party: party,
    ), isFalse);
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      objective: reached.objective, pressure: const SuroyObjectivePressureState(),
      pve: reached.pve, party: party,
    ), isFalse);
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      objective: reached.objective, pressure: reached.pressure,
      pve: SuroyPveRuntimeState(enemies: reached.pve.enemies, waves: reached.pve.waves),
      party: party,
    ), isFalse);
    final aswang = party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.aswang);
    final occupied = const SuroyPlayerPartyRuntime().move(
      state: party, runtimeId: aswang.runtimeId, destinationHex: 1,
    );
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      objective: reached.objective, pressure: reached.pressure,
      pve: reached.pve, party: occupied,
    ), isFalse);
    expect(_progression.spawn(pve: reached.pve, party: occupied), same(reached.pve));
    final defeated = const SuroyPlayerPartyRuntime().applyDamage(
      state: party, runtimeId: aswang.runtimeId, damage: aswang.hp,
    );
    expect(_progression.canEnter(
      phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      objective: reached.objective, pressure: reached.pressure,
      pve: reached.pve, party: defeated,
    ), isFalse);
  });

  test('spawn preserves waves and IDs; defeated boss never remanifests', () {
    final reached = _clearedWaves();
    final party = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(
      const SuroyPlayerPartyState(),
    );
    final spawned = _progression.spawn(pve: reached.pve, party: party);
    final boss = spawned.book1Bosses[_bossId]!;
    expect(boss.boss, SuroyBook1EndgameBoss.tiyanak);
    expect(boss.hex, SuroyBook1EndgameDavaoProfile.hiddenBossHex);
    expect(boss.maxHp, 35);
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

  for (final targetHex in <int>[20, 1]) {
    test('boss turn delegates existing Tiyanak behavior at target hex $targetHex', () {
      final bossState = const SuroyPveRuntime().spawnBook1Boss(
        state: const SuroyPveRuntimeState(), boss: SuroyBook1EndgameBoss.tiyanak,
        hex: 26, maxHp: 35,
      );
      final ordinary = SuroyPveRuntimeState(enemies: <String, SuroyPveEnemy>{
        _bossId: const SuroyPveEnemy(
          runtimeId: _bossId, waveId: 'comparison', being: SuroyGabaBeingKind.tiyanak,
          modifiers: <SuroyGabaModifier>{}, hex: 26, hp: 35, maxHp: 35,
        ),
      });
      final targets = <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: targetHex, hp: 80),
      ];
      final expected = _engine.resolveAgainstTargets(
        state: ordinary, targets: targets, accessibleHexes: _hexes,
      );
      final actual = _engine.resolveAgainstTargets(
        state: bossState, targets: targets, accessibleHexes: _hexes,
        resolveDavaoTiyanakBoss: true,
      );
      expect(_actions(actual), _actions(expected));
      expect(actual.totalPlayerDamage, expected.totalPlayerDamage);
      expect(actual.damageByBeingId, expected.damageByBeingId);
      expect(actual.state.book1Bosses[_bossId]!.hex, expected.state.enemies[_bossId]!.hex);
      expect(actual.state.enemies, isEmpty);
      expect(actual.state.waves, isEmpty);
      expect(actual.state.nextRuntimeOrdinal, bossState.nextRuntimeOrdinal);
      expect(actual.state.book1Bosses[_bossId]!.hp, 35);
      expect(actual.actions.single.kind,
          targetHex == 20 ? SuroyPveEnemyTurnKind.attack : SuroyPveEnemyTurnKind.move);
      if (targetHex == 20) expect(actual.totalPlayerDamage, 10);
    });
  }

  test('opt-in respects physical bodies and consumes boss status once', () {
    final state = const SuroyPveRuntime().spawnBook1Boss(
      state: const SuroyPveRuntimeState(), boss: SuroyBook1EndgameBoss.tiyanak,
      hex: 26, maxHp: 35,
    );
    final status = const SuroyPveStatusState().disableAttackForTurns(_bossId, 1);
    final blocked = _engine.resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'visible', hex: 20, hp: 80),
      ],
      accessibleHexes: _hexes, reservedHexes: _hexes.where((h) => h != 26).toSet(),
      resolveDavaoTiyanakBoss: true, statusState: status,
    );
    expect(blocked.actions.single.kind, SuroyPveEnemyTurnKind.none);
    expect(blocked.state.book1Bosses[_bossId]!.hex, 26);
    expect(blocked.totalPlayerDamage, 0);
    expect(blocked.statusState.attackDisabled(_bossId), isFalse);
    expect(blocked.state.enemies, isEmpty);
  });

  test('default engine and Manananggal remain outside the Tiyanak adapter', () {
    var state = const SuroyPveRuntime().spawnBook1Boss(
      state: const SuroyPveRuntimeState(), boss: SuroyBook1EndgameBoss.tiyanak,
      hex: 26, maxHp: 35,
    );
    state = const SuroyPveRuntime().spawnBook1Boss(
      state: state, boss: SuroyBook1EndgameBoss.manananggal, hex: 28, maxHp: 70,
    );
    final original = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(state);
    final result = _engine.resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 20, hp: 80),
      ],
      accessibleHexes: _hexes,
    );
    expect(result.actions, isEmpty);
    expect(SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(result.state), original);
    final opted = _engine.resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 20, hp: 80),
      ],
      accessibleHexes: _hexes, resolveDavaoTiyanakBoss: true,
    );
    expect(opted.state.book1Bosses['book1_boss_manananggal'],
        same(state.book1Bosses['book1_boss_manananggal']));
    expect(opted.actions, hasLength(1));
    expect(opted.actions.single.enemyId, _bossId);
    expect(SuroyGabaBeingKind.values.map((kind) => kind.name), isNot(contains('manananggal')));
  });
}
