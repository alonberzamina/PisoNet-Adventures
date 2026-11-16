import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_basic_action_reducer.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

int _hex(int row, int column) => HexEngagementRules.globalHexAt(row, column);

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'sirena': 1, 'aswang': 1},
      trapTrayQuantities: const <String, int>{'snare_wire': 1},
      powerTrayQuantities: const <String, int>{},
    );

BattleBeingInstance _unit(String id, String beingId, String ownerId, int hex) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  return BattleBeingInstance(
    instanceId: id,
    ownerId: ownerId,
    being: being,
    zoneIndex: hex ~/ 6,
    hp: 85,
    maxHp: 85,
  );
}

Map<String, Object?> _state(DulaMatchController match) => <String, Object?>{
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 180,
    };

void main() {
  test('M3.1 Water Travel reaches a Water destination through engagement', () {
    final origin = _hex(0, 7); // Display Hex 8 has Water affinity.
    final enemy = _hex(0, 8);
    final destination = _hex(1, 9); // Display Hex 20 has Water affinity.
    expect(HexEngagementRules.distance(origin, destination), 3);
    expect(HexEngagementRules.isEngagedAt(origin, <int>{enemy}), isTrue);

    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: false,
      occupiedHexes: <int>{enemy},
      enemyHexes: <int>{enemy},
    );
    expect(legal, contains(destination));
  });

  test('M3.1 Water Travel rejects a dry distant destination', () {
    final origin = _hex(0, 7); // Display Hex 8: Water.
    final dryDestination = _hex(1, 4); // Display Hex 15: Clearing.
    expect(HexEngagementRules.distance(origin, dryDestination), 3);

    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: false,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
    );
    expect(legal, isNot(contains(dryDestination)));
  });

  test('M3.1 connected Flash Flood water forms a Water Travel route', () {
    final origin = _hex(0, 7); // Display Hex 8: permanent Water.
    final floodedDestination = _hex(1, 4); // Display Hex 15: temporary Water.
    final floodedRoute = <int>{
      _hex(0, 6), // Display Hex 7.
      _hex(0, 5), // Display Hex 6.
      floodedDestination,
    };
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: false,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
      temporaryWaterHexes: floodedRoute,
    );
    expect(legal, contains(floodedDestination));
  });

  test('M3.1 disconnected flooded destination does not qualify', () {
    final origin = _hex(0, 7); // Display Hex 8: permanent Water.
    final isolatedFloodedDestination = _hex(1, 4); // Display Hex 15.
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: false,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
      temporaryWaterHexes: <int>{isolatedFloodedDestination},
    );
    expect(legal, isNot(contains(isolatedFloodedDestination)));
  });

  test('M3.1 authoritative controller rejects distant dry destination', () {
    final match = _match()..round = 2;
    final origin = _hex(0, 7); // Display Hex 8: Water.
    final dryDestination = _hex(1, 4); // Display Hex 15: Clearing.
    final sirena = _unit('maya-sirena', 'sirena', 'player_a', origin);
    match.activeBeings.add(sirena);
    match.setBeingExactHex(sirena.instanceId, origin);
    match.selectBattleBeing(sirena);

    final result = match.moveSelectedToExactHexZone(
      destinationZone: dryDestination ~/ 6,
      steps: HexEngagementRules.distance(origin, dryDestination),
      destinationHex: dryDestination,
    );

    expect(result.ok, isFalse);
    expect(result.message, contains('connected Water-affinity route'));
    expect(match.exactHexByBeingInstance[sirena.instanceId], origin);
  });

  test('M2.18 newly summoned Sirena remains Move 1 on Water', () {
    final origin = _hex(1, 7);
    final adjacent = _hex(1, 6);
    final twoAway = _hex(1, 5);
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: true,
      occupiedHexes: const <int>{},
      enemyHexes: <int>{_hex(1, 8)},
    );
    expect(legal, contains(adjacent));
    expect(legal, isNot(contains(twoAway)));
  });

  test('M3.1 Water Travel requires Water at both ends and blocks occupation', () {
    final dryOrigin = _hex(1, 4);
    final waterOrigin = _hex(1, 7);
    final occupied = _hex(1, 5);
    expect(
      HexEngagementRules.movementAllowance(
        beingId: 'sirena',
        origin: dryOrigin,
        baseMove: 1,
        newlySummoned: false,
      ),
      1,
    );
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'sirena',
      origin: waterOrigin,
      baseMove: 1,
      newlySummoned: false,
      occupiedHexes: <int>{occupied},
      enemyHexes: const <int>{},
    );
    expect(legal, isNot(contains(occupied)));
  });

  test('M2.18 LAN host accepts Water Travel and still triggers Snare Wire', () {
    final match = _match()..round = 2;
    final origin = _hex(0, 7);
    final destination = _hex(2, 9);
    final enemyHex = _hex(0, 6);
    expect(HexEngagementRules.distance(origin, destination), 3);
    final sirena = _unit('maya-sirena', 'sirena', 'player_a', origin);
    final enemy = _unit('diego-aswang', 'aswang', 'player_b', enemyHex);
    match.activeBeings.addAll(<BattleBeingInstance>[sirena, enemy]);
    match.setBeingExactHex(sirena.instanceId, origin);
    match.setBeingExactHex(enemy.instanceId, enemyHex);
    expect(
      match.deployTrap(
        playerId: 'player_b',
        trap: match.trapById('snare_wire')!,
        zoneIndex: destination ~/ 6,
        globalHex: destination,
      ).ok,
      isTrue,
    );

    final next = LocalDulaBasicActionReducer.reduce(
      _state(match),
      LocalDulaSyncAction(
        actionId: 'm2-18-water-travel',
        playerId: 'player_a',
        expectedRevision: 0,
        kind: LocalDulaSyncActionKind.move,
        payload: <String, Object?>{
          'beingInstanceId': sirena.instanceId,
          'destinationHex': destination,
        },
      ),
    );
    expect(next, isNotNull);
    final synced = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(next!['match']! as Map),
    );
    expect(synced.exactHexByBeingInstance[sirena.instanceId], destination);
    expect(synced.deployedTraps, isEmpty);
    expect(synced.isAttackDisabled(sirena.instanceId), isTrue);
    expect(synced.movementDisabledThroughRoundByBeing[sirena.instanceId], 3);
  });
}
