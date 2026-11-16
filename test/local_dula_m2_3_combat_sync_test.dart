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
        'tikbalang': 1,
        'sirena': 1,
      },
      trapTrayQuantities: const <String, int>{},
      powerTrayQuantities: const <String, int>{},
    );

Map<String, Object?> _state(DulaMatchController match) => <String, Object?>{
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'battleTray': const <String, int>{
        'being:aswang': 2,
        'being:duwende': 2,
        'being:tikbalang': 1,
        'being:sirena': 1,
      },
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 180,
    };

void _summon(DulaMatchController match, String beingId, int hex) {
  final being = match.loadout.firstWhere((candidate) => candidate.id == beingId);
  match.selectCoin(being);
  expect(match.summonSelectedCoin(destinationHex: hex).ok, isTrue);
}

void main() {
  test('M2.3 host resolves exact-hex single-target damage', () {
    final match = _match();
    _summon(match, 'aswang', 0);
    expect(match.passAction().ok, isTrue);
    _summon(match, 'duwende', 1);
    expect(match.passAction().ok, isTrue);
    final attacker = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_a',
    );
    final target = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_b',
    );
    final beforeHp = target.hp;
    final next = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'player_a-4-1',
        playerId: 'player_a',
        expectedRevision: 4,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': attacker.instanceId,
          'attackId': 'aswang_claw',
          'targetBeingInstanceId': target.instanceId,
        },
      ),
    );
    expect(next, isNotNull);
    final resolved = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(next!['match']! as Map),
    );
    final damaged = resolved.activeBeings.firstWhere(
      (being) => being.instanceId == target.instanceId,
    );
    expect(damaged.hp, beforeHp - 36);
    expect(next['lastAction'], isA<Map>());
  });

  test('M2.3 host resolves zero-damage Punso around the authoritative primary hex', () {
    final match = _match();
    _summon(match, 'duwende', 0);
    expect(match.passAction().ok, isTrue);
    match.playerBAllanEnergy = 5;
    _summon(match, 'aswang', 1);
    _summon(match, 'tikbalang', 2);
    expect(match.passAction().ok, isTrue);
    final attacker = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_a',
    );
    final enemyHp = <String, int>{
      for (final being in match.activeBeings)
        if (being.ownerId == 'player_b') being.instanceId: being.hp,
    };
    final next = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'player_a-4-2',
        playerId: 'player_a',
        expectedRevision: 4,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': attacker.instanceId,
          'attackId': 'duwende_earth_ripple',
          'primaryHex': 1,
        },
      ),
    );
    expect(next, isNotNull);
    final resolved = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(next!['match']! as Map),
    );
    for (final being in resolved.activeBeings.where(
      (being) => being.ownerId == 'player_b',
    )) {
      expect(being.hp, enemyHp[being.instanceId]);
    }
  });

  test('M2.3 rejects an exact-hex target outside the attack range', () {
    final match = _match();
    _summon(match, 'aswang', 0);
    expect(match.passAction().ok, isTrue);
    _summon(match, 'duwende', 24);
    expect(match.passAction().ok, isTrue);
    final attacker = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_a',
    );
    final target = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_b',
    );
    final rejected = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'player_a-4-3',
        playerId: 'player_a',
        expectedRevision: 4,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': attacker.instanceId,
          'attackId': 'aswang_claw',
          'targetBeingInstanceId': target.instanceId,
        },
      ),
    );
    expect(rejected, isNull);
  });

  test('M2.3 accepts Sirena Luring Song at exact distance three', () {
    final match = _match();
    _summon(match, 'sirena', 0);
    expect(match.passAction().ok, isTrue);
    _summon(match, 'duwende', 7);
    expect(match.passAction().ok, isTrue);
    final attacker = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_a',
    );
    final next = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'player_a-4-4',
        playerId: 'player_a',
        expectedRevision: 4,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': attacker.instanceId,
          'attackId': 'sirena_luring_song',
          'targetBeingInstanceId': match.activeBeings
              .firstWhere((being) => being.ownerId == 'player_b')
              .instanceId,
        },
      ),
    );
    expect(HexEngagementRules.distance(0, 7), 3);
    expect(next, isNotNull);
  });

  test('M2.3 authoritative damage synchronizes a Being defeat', () {
    final match = _match();
    _summon(match, 'aswang', 0);
    expect(match.passAction().ok, isTrue);
    _summon(match, 'duwende', 1);
    expect(match.passAction().ok, isTrue);
    final attacker = match.activeBeings.firstWhere(
      (being) => being.ownerId == 'player_a',
    );
    final targetIndex = match.activeBeings.indexWhere(
      (being) => being.ownerId == 'player_b',
    );
    final target = match.activeBeings[targetIndex];
    match.activeBeings[targetIndex] = target.copyWith(hp: 20);
    final next = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'player_a-4-5',
        playerId: 'player_a',
        expectedRevision: 4,
        kind: LocalDulaSyncActionKind.attackBeing,
        payload: <String, Object?>{
          'attackerInstanceId': attacker.instanceId,
          'attackId': 'aswang_claw',
          'targetBeingInstanceId': target.instanceId,
        },
      ),
    );
    expect(next, isNotNull);
    final resolved = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(next!['match']! as Map),
    );
    expect(
      resolved.activeBeings.firstWhere(
        (being) => being.instanceId == target.instanceId,
      ).hp,
      0,
    );
  });

  test('M2.3 Being combat remains wired after Player attack sync', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains("'targetBeingInstanceId':target.instanceId"));
    expect(source, contains("'primaryHex':primaryHex"));
    expect(source, contains('courtConnectionLabel'));
    expect(source, contains('RECONNECTING… COURT STATE IS SAFE'));
    expect(source, contains('LocalDulaSyncActionKind.attackPlayer'));
    expect(source, contains("lastAction['kind']=='attackBeing'"));
  });
}
