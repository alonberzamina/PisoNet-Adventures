import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
      beingTrayQuantities: const <String, int>{
        'aswang': 2,
        'duwende': 2,
        'kapre': 1,
      },
      trapTrayQuantities: const <String, int>{'guardian_veil': 1},
      powerTrayQuantities: const <String, int>{},
    );

Map<String, Object?> _state(DulaMatchController match) => <String, Object?>{
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 180,
    };

void _summon(DulaMatchController match, String beingId, int hex) {
  final being = match.loadout.firstWhere((candidate) => candidate.id == beingId);
  match.selectCoin(being);
  expect(match.summonSelectedCoin(destinationHex: hex).ok, isTrue);
}

DulaMatchController _directReady({bool guarded = false}) {
  final match = _match();
  _summon(match, 'aswang', 0);
  expect(match.passAction().ok, isTrue);
  if (guarded) _summon(match, 'duwende', 24);
  expect(match.passAction().ok, isTrue);
  final attacker = match.activeBeings.firstWhere(
    (being) => being.ownerId == 'player_a',
  );
  match.setBeingExactHex(attacker.instanceId, 25);
  match.playerBAllanEnergy = 2;
  return match;
}

LocalDulaSyncAction _attack(DulaMatchController match) {
  final attacker = match.activeBeings.firstWhere(
    (being) => being.ownerId == 'player_a',
  );
  return LocalDulaSyncAction(
    actionId: 'player_a-direct',
    playerId: 'player_a',
    expectedRevision: 0,
    kind: LocalDulaSyncActionKind.attackPlayer,
    payload: <String, Object?>{
      'attackerInstanceId': attacker.instanceId,
      'attackId': 'aswang_claw',
      'targetPlayerId': 'player_b',
    },
  );
}

void main() {
  test('M2.4 host enforces Home Guard before direct Bisig damage', () {
    final match = _directReady(guarded: true);
    expect(
      LocalDulaBasicActionReducer.reduce(_state(match), _attack(match)),
      isNull,
    );
  });

  test('M2.4 host resolves direct AOE against the Player Gate', () {
    final match = _match();
    _summon(match, 'kapre', 0);
    expect(match.passAction().ok, isTrue);
    expect(match.passAction().ok, isTrue);
    final attacker = match.activeBeings.single;
    // A current Player-reaching AOE must remain able to target the Bisig
    // after the attacker advances into the opposing HOME edge.
    match.setBeingExactHex(attacker.instanceId, 25);
    final beforeActions = match.currentActionsRemaining;
    final resolved = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'player_a-direct-aoe',
        playerId: 'player_a',
        expectedRevision: 0,
        kind: LocalDulaSyncActionKind.attackPlayer,
        payload: <String, Object?>{
          'attackerInstanceId': attacker.instanceId,
          'attackId': 'kapre_heavy_strike',
          'targetPlayerId': 'player_b',
        },
      ),
    );
    expect(resolved, isNotNull);
    final updated = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(resolved!['match']! as Map),
    );
    expect(updated.currentPlayerId, 'player_a');
    expect(updated.currentActionsRemaining, beforeActions - 1);
  });

  test('M2.4 direct attack opens a defender-owned Guardian Veil window', () {
    final match = _directReady();
    final declared = LocalDulaBasicActionReducer.reduce(
      _state(match),
      _attack(match),
    );
    expect(declared, isNotNull);
    final pending = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(declared!['match']! as Map),
    );
    expect(pending.hasPendingReactiveInterception, isTrue);
    expect(pending.pendingDirectAttackTargetPlayerId, 'player_b');
    expect(pending.playerBLife, 5);

    const block = LocalDulaSyncAction(
      actionId: 'player_b-block',
      playerId: 'player_b',
      expectedRevision: 1,
      kind: LocalDulaSyncActionKind.activateTrap,
      payload: <String, Object?>{
        'trapId': 'guardian_veil',
        'activate': true,
        'targetPlayerId': 'player_b',
      },
    );
    expect(isLocalDulaActionAuthorized(declared, block), isTrue);
    final blocked = LocalDulaBasicActionReducer.reduce(declared, block);
    expect(blocked, isNotNull);
    final resolved = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(blocked!['match']! as Map),
    );
    expect(resolved.playerBLife, 5);
    expect(resolved.hasPendingReactiveInterception, isFalse);
    final attacker = resolved.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_a',
    );
    expect(resolved.hasAttackedThisRound(attacker.instanceId), isTrue);
  });

  test('M2.4 Guardian decline resolves one synchronized Heart loss', () {
    final match = _directReady();
    final declared = LocalDulaBasicActionReducer.reduce(
      _state(match),
      _attack(match),
    )!;
    const decline = LocalDulaSyncAction(
      actionId: 'player_b-decline',
      playerId: 'player_b',
      expectedRevision: 1,
      kind: LocalDulaSyncActionKind.activateTrap,
      payload: <String, Object?>{
        'trapId': 'guardian_veil',
        'activate': false,
        'targetPlayerId': 'player_b',
      },
    );
    final resolvedState = LocalDulaBasicActionReducer.reduce(declared, decline);
    expect(resolvedState, isNotNull);
    final resolved = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(resolvedState!['match']! as Map),
    );
    expect(resolved.playerBLife, 4);
    expect(resolved.hasPendingReactiveInterception, isFalse);
  });

  test('M2.4 authority commits declaration and defender reaction revisions', () {
    final match = _directReady();
    final authority = LocalDulaMatchAuthority(_state(match));
    final declared = authority.apply(
      _attack(match),
      LocalDulaBasicActionReducer.reduce,
    );
    expect(declared.accepted, isTrue);
    expect(authority.snapshot.revision, 1);

    const block = LocalDulaSyncAction(
      actionId: 'player_b-revision-block',
      playerId: 'player_b',
      expectedRevision: 1,
      kind: LocalDulaSyncActionKind.activateTrap,
      payload: <String, Object?>{
        'trapId': 'guardian_veil',
        'activate': true,
        'targetPlayerId': 'player_b',
      },
    );
    final blocked = authority.apply(
      block,
      LocalDulaBasicActionReducer.reduce,
    );
    expect(blocked.accepted, isTrue);
    expect(authority.snapshot.revision, 2);
    final resolved = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(authority.snapshot.state['match']! as Map),
    );
    expect(resolved.playerBLife, 5);
  });

  test('M2.4 Court wires Heart, Bisig, Veil, and victory snapshot effects', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('LocalDulaSyncActionKind.attackPlayer'));
    expect(source, contains("'targetPlayerId':playerId"));
    expect(source, contains('LocalDulaSyncActionKind.activateTrap'));
    expect(source, contains('_canLocalNetworkReact'));
    expect(source, contains('courtConnectionLabel'));
    expect(source, contains('CONNECTION LOST · MATCH PRESERVED'));
    expect(source, contains('_finishGauntletAttackSession'));
    expect(source, contains('_beginVictoryPresentation'));
    expect(source, isNot(contains('DIRECT PLAYER ATTACK SYNC ARRIVES')));
  });
}
