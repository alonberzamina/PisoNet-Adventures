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
      beingTrayQuantities: const <String, int>{'aswang': 2, 'duwende': 2},
      trapTrayQuantities: const <String, int>{
        'snare_wire': 2,
        'guardian_veil': 1,
      },
      powerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    );

Map<String, Object?> _state(DulaMatchController match) => <String, Object?>{
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 180,
    };

void main() {
  test('M2.15 host owns exact-hex Snare deployment', () {
    final match = _match();
    final state = LocalDulaBasicActionReducer.reduce(
      _state(match),
      const LocalDulaSyncAction(
        actionId: 'player_a-snare-1',
        playerId: 'player_a',
        expectedRevision: 0,
        kind: LocalDulaSyncActionKind.deployTrap,
        payload: <String, Object?>{
          'trapId': 'snare_wire',
          'destinationHex': 6,
        },
      ),
    );
    expect(state, isNotNull);
    final synced = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(state!['match']! as Map),
    );
    expect(synced.deployedTraps, hasLength(1));
    expect(synced.deployedTraps.single.trap.id, 'snare_wire');
    expect(synced.deployedTraps.single.globalHex, 6);
  });

  test('M2.15 host activates Ipo-ipo and snapshots every effect', () {
    final match = _match();
    final aswang = match.loadout.firstWhere((being) => being.id == 'aswang');
    match.selectCoin(aswang);
    expect(match.summonSelectedCoin(destinationHex: 0).ok, isTrue);
    expect(match.passAction().ok, isTrue);
    final duwende = match.loadout.firstWhere((being) => being.id == 'duwende');
    match.selectCoin(duwende);
    expect(match.summonSelectedCoin(destinationHex: 24).ok, isTrue);
    expect(match.passAction().ok, isTrue);
    match.playerAAllanEnergy = 4;
    match.setBeingExactHex(match.activeBeings[0].instanceId, 13);
    match.setBeingExactHex(match.activeBeings[1].instanceId, 16);
    expect(
      match.deployTrap(
        playerId: 'player_a',
        trap: match.trapById('snare_wire')!,
        zoneIndex: 1,
        globalHex: 7,
      ).ok,
      isTrue,
    );

    final state = LocalDulaBasicActionReducer.reduce(
      _state(match),
      const LocalDulaSyncAction(
        actionId: 'player_a-ipo-1',
        playerId: 'player_a',
        expectedRevision: 0,
        kind: LocalDulaSyncActionKind.activatePower,
        payload: <String, Object?>{'powerId': 'ipo_ipo'},
      ),
    );
    expect(state, isNotNull);
    final synced = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(state!['match']! as Map),
    );
    expect(synced.playerAAllanEnergy, 0);
    expect(synced.powerCopiesRemaining('player_a', 'ipo_ipo'), 0);
    expect(synced.disabledTrapInstanceIds, hasLength(1));
    expect(
      synced.activeBeings.every((being) =>
          synced.exactHexByBeingInstance[being.instanceId]! ~/ 6 ==
          synced.homeZoneIndexFor(being.ownerId)),
      isTrue,
    );
  });

  test('M2.15 protocol serializes synchronized tactical Coin intents', () {
    const snare = LocalDulaSyncAction(
      actionId: 'snare-contract',
      playerId: 'player_a',
      expectedRevision: 4,
      kind: LocalDulaSyncActionKind.deployTrap,
      payload: <String, Object?>{
        'trapId': 'snare_wire',
        'destinationHex': 7,
      },
    );
    const ipoIpo = LocalDulaSyncAction(
      actionId: 'ipo-contract',
      playerId: 'player_b',
      expectedRevision: 9,
      kind: LocalDulaSyncActionKind.activatePower,
      payload: <String, Object?>{'powerId': 'ipo_ipo'},
    );

    final decodedSnare = LocalDulaSyncAction.fromJson(snare.toJson());
    final decodedPower = LocalDulaSyncAction.fromJson(ipoIpo.toJson());
    expect(decodedSnare.kind, LocalDulaSyncActionKind.deployTrap);
    expect(decodedSnare.payload['destinationHex'], 7);
    expect(decodedPower.kind, LocalDulaSyncActionKind.activatePower);
    expect(decodedPower.payload['powerId'], 'ipo_ipo');
  });
}
