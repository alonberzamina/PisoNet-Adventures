import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/core/models/trap_coin.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_basic_action_reducer.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'sirena': 1, 'aswang': 1},
      trapTrayQuantities: const <String, int>{'snare_wire': 1},
      powerTrayQuantities: const <String, int>{},
    )..round = 2;

BattleBeingInstance _unit({
  required String id,
  required String owner,
  required String beingId,
  required int hex,
}) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  final profile = combatProfileFor(beingId);
  return BattleBeingInstance(
    instanceId: id,
    ownerId: owner,
    being: being,
    zoneIndex: hex ~/ 6,
    hp: profile.maxHp,
    maxHp: profile.maxHp,
  );
}

({DulaMatchController match, BattleBeingInstance sirena, BattleBeingInstance target})
    _positionedMatch() {
  final match = _match();
  final sirenaHex = HexEngagementRules.globalHexAt(1, 2);
  final targetHex = HexEngagementRules.globalHexAt(1, 5);
  final sirena = _unit(
    id: 'maya-sirena',
    owner: 'player_a',
    beingId: 'sirena',
    hex: sirenaHex,
  );
  final target = _unit(
    id: 'diego-aswang',
    owner: 'player_b',
    beingId: 'aswang',
    hex: targetHex,
  );
  match.activeBeings.addAll(<BattleBeingInstance>[sirena, target]);
  match.setBeingExactHex(sirena.instanceId, sirenaHex);
  match.setBeingExactHex(target.instanceId, targetHex);
  return (match: match, sirena: sirena, target: target);
}

BeingAttack _song() => combatProfileFor('sirena').attacks
    .firstWhere((attack) => attack.id == 'sirena_luring_song');

void _selectSong(
  DulaMatchController match,
  BattleBeingInstance sirena,
  BattleBeingInstance target,
) {
  match.selectBattleBeing(sirena);
  match.selectAttack(_song());
  match.selectBattleBeing(target);
}

void main() {
  test('COMBAT-M4 profile is single-enemy zero-damage control', () {
    final song = _song();
    expect(song.name, 'Luring Song');
    expect(song.range, AttackRange.range2);
    expect(song.area, AreaPattern.single);
    expect(song.damage, 0);
    expect(song.playerReach, isFalse);
  });

  test('pull moves exactly one connected hex toward Sirena without damage', () {
    final state = _positionedMatch();
    final beforeHex = state.match.exactHexByBeingInstance[state.target.instanceId]!;
    final sirenaHex = state.match.exactHexByBeingInstance[state.sirena.instanceId]!;
    final beforeHp = state.target.hp;
    _selectSong(state.match, state.sirena, state.target);

    final result = state.match.attackSelectedTarget(exactHexRangeValidated: true);
    final afterHex = state.match.exactHexByBeingInstance[state.target.instanceId]!;
    final refreshed = state.match.activeBeings
        .firstWhere((being) => being.instanceId == state.target.instanceId);

    expect(result.ok, isTrue);
    expect(HexEngagementRules.distance(beforeHex, afterHex), 1);
    expect(HexEngagementRules.distance(afterHex, sirenaHex), 2);
    expect(refreshed.hp, beforeHp);
    expect(state.match.lastMovedRoundByBeing, isNot(contains(state.target.instanceId)));
  });

  test('adjacent enemy, occupied landing, and Player targeting are illegal', () {
    final state = _positionedMatch();
    final sirenaHex = state.match.exactHexByBeingInstance[state.sirena.instanceId]!;
    final adjacentHex = HexEngagementRules.adjacentHexes(sirenaHex).first;
    state.match.setBeingExactHex(state.target.instanceId, adjacentHex);
    expect(
      state.match.canUseLuringSongOn(attacker: state.sirena, target: state.target),
      isFalse,
    );
    expect(
      state.match.canBeingDirectlyAttackPlayer(
        attacker: state.sirena,
        playerId: 'player_b',
        attack: _song(),
        attackerGlobalHex: HexEngagementRules.globalHexAt(1, 9),
      ),
      isFalse,
    );

    final blocked = _positionedMatch();
    final destination = blocked.match.luringSongPullDestination(
      attacker: blocked.sirena,
      target: blocked.target,
    )!;
    final blockers = HexEngagementRules.adjacentHexes(
      blocked.match.exactHexByBeingInstance[blocked.target.instanceId]!,
    ).where((hex) =>
        HexEngagementRules.distance(
          hex,
          blocked.match.exactHexByBeingInstance[blocked.sirena.instanceId]!,
        ) == 2);
    var index = 0;
    for (final hex in blockers) {
      final blocker = _unit(
        id: 'blocker-${index++}',
        owner: 'player_a',
        beingId: 'aswang',
        hex: hex,
      );
      blocked.match.activeBeings.add(blocker);
      blocked.match.setBeingExactHex(blocker.instanceId, hex);
    }
    expect(destination, isNotNull);
    expect(
      blocked.match.luringSongPullDestination(
        attacker: blocked.sirena,
        target: blocked.target,
      ),
      isNull,
    );
    expect(
      blocked.match.luringSongUnavailableMessage(
        attacker: blocked.sirena,
        target: blocked.target,
      ),
      'LURING SONG BLOCKED — NO EMPTY HEX TOWARD SIRENA',
    );
    expect(
      state.match.luringSongUnavailableMessage(
        attacker: state.sirena,
        target: state.target,
      ),
      'LURING SONG BLOCKED — TARGET ALREADY ADJACENT',
    );
  });

  test('forced entry activates Snare Wire and does not spend enemy MOVE', () {
    final state = _positionedMatch();
    final destination = state.match.luringSongPullDestination(
      attacker: state.sirena,
      target: state.target,
    )!;
    final snare = prototypeTraps.firstWhere((trap) => trap.id == 'snare_wire');
    state.match.deployedTraps.add(DeployedTrapInstance(
      instanceId: 'diego-snare',
      ownerId: 'player_b',
      trap: snare,
      zoneIndex: destination ~/ 6,
      globalHex: destination,
    ));
    _selectSong(state.match, state.sirena, state.target);

    expect(state.match.attackSelectedTarget(exactHexRangeValidated: true).ok, isTrue);
    expect(state.match.deployedTraps, isEmpty);
    expect(state.match.isAttackDisabled(state.target.instanceId), isTrue);
    expect(state.match.lastMovedRoundByBeing, isNot(contains(state.target.instanceId)));
  });

  test('reuse is blocked in R+1, restored in R+2, and snapshot-safe', () {
    final state = _positionedMatch();
    _selectSong(state.match, state.sirena, state.target);
    expect(state.match.attackSelectedTarget(exactHexRangeValidated: true).ok, isTrue);
    state.match.round = 3;
    expect(state.match.isLuringSongOnCooldown(state.sirena.instanceId), isTrue);

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(state.match),
    );
    expect(restored.isLuringSongOnCooldown(state.sirena.instanceId), isTrue);
    restored.round = 4;
    expect(restored.isLuringSongOnCooldown(state.sirena.instanceId), isFalse);

    final legacy = DulaMatchSnapshotCodec.encode(restored)
      ..remove('luringSongLastUsedRoundByBeing');
    expect(DulaMatchSnapshotCodec.decode(legacy).luringSongLastUsedRoundByBeing,
        isEmpty);
  });

  test('AI enumerates and executes the same authoritative pull', () {
    final state = _positionedMatch();
    final hexes = Map<String, int>.from(state.match.exactHexByBeingInstance);
    final action = DulaAiAction(
      kind: DulaAiActionKind.attackBeing,
      actorInstanceId: state.sirena.instanceId,
      attackId: 'sirena_luring_song',
      targetInstanceId: state.target.instanceId,
    );
    final legal = const DulaLegalActionEnumerator().enumerate(
      match: state.match,
      playerId: 'player_a',
      occupiedHexes: hexes.values.toSet(),
      courtHexes: List<int>.generate(HexEngagementRules.hexCount, (i) => i),
      beingHexByInstance: hexes,
    );
    expect(legal, contains(action));

    final result = const DulaAiActionExecutor().execute(
      match: state.match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: state.match.turnSequence,
      action: action,
      beingHexByInstance: hexes,
    );
    expect(result.ok, isTrue);
    expect(result.movedInstanceId, state.target.instanceId);
    expect(result.destinationHex, hexes[state.target.instanceId]);
  });

  test('Local/Wi-Fi reducer publishes the pulled target hex', () {
    final state = _positionedMatch();
    final next = LocalDulaBasicActionReducer.reduce(
      <String, Object?>{
        'courtId': HexEngagementRules.courtId,
        'match': DulaMatchSnapshotCodec.encode(state.match),
        'currentPlayerId': 'player_a',
        'turnSeconds': 180,
      },
      LocalDulaSyncAction(
        actionId: 'luring-song-1',
        playerId: 'player_a',
        expectedRevision: 1,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': state.sirena.instanceId,
          'attackId': 'sirena_luring_song',
          'targetBeingInstanceId': state.target.instanceId,
        },
      ),
    );
    expect(next, isNotNull);
    final restored = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(next!['match']! as Map),
    );
    expect(
      HexEngagementRules.distance(
        restored.exactHexByBeingInstance[state.sirena.instanceId]!,
        restored.exactHexByBeingInstance[state.target.instanceId]!,
      ),
      2,
    );
  });
}
