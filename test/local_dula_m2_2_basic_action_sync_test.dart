import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_basic_action_reducer.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{
        'aswang': 2,
        'duwende': 2,
      },
      trapTrayQuantities: const <String, int>{'snare_wire': 1},
      powerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    );

Map<String, Object?> _state(DulaMatchController match) => <String, Object?>{
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'battleTray': const <String, int>{
        'being:aswang': 2,
        'being:duwende': 2,
        'trap:snare_wire': 1,
        'power:ipo_ipo': 1,
      },
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 180,
    };

void main() {
  test('M2.2 host reducer accepts legal Summon and rejects occupied hexes', () {
    final initial = _state(_match());
    const summon = LocalDulaSyncAction(
      actionId: 'player_a-0-1',
      playerId: 'player_a',
      expectedRevision: 0,
      kind: LocalDulaSyncActionKind.summon,
      payload: <String, Object?>{
        'beingId': 'duwende',
        'destinationHex': 0,
      },
    );
    final next = LocalDulaBasicActionReducer.reduce(initial, summon);
    expect(next, isNotNull);
    final match = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(next!['match']! as Map),
    );
    expect(match.activeBeings.single.being.id, 'duwende');
    expect(match.exactHexByBeingInstance.values.single, 0);
    expect(next['currentPlayerId'], 'player_a');

    const occupied = LocalDulaSyncAction(
      actionId: 'player_a-1-2',
      playerId: 'player_a',
      expectedRevision: 1,
      kind: LocalDulaSyncActionKind.summon,
      payload: <String, Object?>{
        'beingId': 'aswang',
        'destinationHex': 0,
      },
    );
    expect(LocalDulaBasicActionReducer.reduce(next, occupied), isNull);
  });

  test('M2.2 host commits one revision and rejects malformed combat', () {
    final session = LocalDulaLanSession()
      ..role = LocalDulaRole.host
      ..phase = LocalDulaPhase.connected
      ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
        revision: 0,
        state: _state(_match()),
      );
    addTearDown(session.dispose);

    final action = session.submitMatchAction(
      LocalDulaSyncActionKind.summon,
      payload: const <String, Object?>{
        'beingId': 'aswang',
        'destinationHex': 1,
      },
    );
    expect(action, isNotNull);
    final decision = session.commitNextPendingAction(
      LocalDulaBasicActionReducer.reduce,
    );
    expect(decision?.accepted, isTrue);
    expect(session.matchRevision, 1);
    expect(session.matchSnapshot?.committedActionId, action?.actionId);

    final combat = session.submitMatchAction(
      LocalDulaSyncActionKind.attackBeing,
      payload: const <String, Object?>{},
    );
    expect(combat, isNotNull);
    final rejected = session.commitNextPendingAction(
      LocalDulaBasicActionReducer.reduce,
    );
    expect(rejected?.type, LocalDulaSyncDecisionType.illegal);
    expect(session.matchRevision, 1);
  });

  test('M2.2 Court binds basic intents while later actions stay locked', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    expect(source, contains('LocalDulaSyncActionKind.summon'));
    expect(source, contains('LocalDulaSyncActionKind.move'));
    expect(source, contains('LocalDulaSyncActionKind.pass'));
    expect(source, contains('LocalDulaBasicActionReducer.reduce'));
    expect(source, contains('courtConnectionLabel'));
    expect(source, contains('CONNECTION LOST · MATCH PRESERVED'));
    expect(source, contains('LocalDulaSyncActionKind.attackPlayer'));
    expect(lobby, contains("'currentPlayerId': match.currentPlayerId"));
  });
}
