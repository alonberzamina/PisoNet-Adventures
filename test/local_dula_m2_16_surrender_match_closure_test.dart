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
      'turnSeconds': 97,
    };

LocalDulaSyncAction _surrender(
  String playerId, {
  int revision = 0,
  String? actionId,
}) =>
    LocalDulaSyncAction(
      actionId: actionId ?? '$playerId-surrender-$revision',
      playerId: playerId,
      expectedRevision: revision,
      kind: LocalDulaSyncActionKind.surrender,
    );

DulaMatchController _decoded(Map<String, Object?> state) =>
    DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(state['match']! as Map),
    );

void main() {
  for (final surrenderingPlayer in <String>['player_a', 'player_b']) {
    test('M2.19 $surrenderingPlayer surrender closes match on owned turn', () {
      final match = _match()..currentPlayerId = surrenderingPlayer;
      final state = LocalDulaBasicActionReducer.reduce(
        _state(match),
        _surrender(surrenderingPlayer),
      );
      expect(state, isNotNull);
      final closed = _decoded(state!);
      expect(closed.matchOver, isTrue);
      expect(
        closed.winnerPlayerId,
        surrenderingPlayer == 'player_a' ? 'player_b' : 'player_a',
      );
      expect(state['turnSeconds'], 97);
      expect((state['lastAction'] as Map)['playerId'], surrenderingPlayer);
      expect((state['lastAction'] as Map)['kind'], 'surrender');
    });
  }

  test('M2.19 surrender rejects off-turn and unknown identities', () {
    final state = _state(_match());
    expect(isLocalDulaActionAuthorized(state, _surrender('player_a')), isTrue);
    expect(isLocalDulaActionAuthorized(state, _surrender('player_b')), isFalse);
    expect(isLocalDulaActionAuthorized(state, _surrender('intruder')), isFalse);
    expect(LocalDulaBasicActionReducer.reduce(state, _surrender('player_b')), isNull);
    expect(
      LocalDulaBasicActionReducer.reduce(state, _surrender('intruder')),
      isNull,
    );
  });

  test('M2.16 host commits one revision and rejects duplicate surrender', () {
    final authority = LocalDulaMatchAuthority(_state(_match()));
    final action = _surrender('player_a', actionId: 'same-surrender');
    final accepted = authority.apply(action, LocalDulaBasicActionReducer.reduce);
    expect(accepted.type, LocalDulaSyncDecisionType.accepted);
    expect(authority.snapshot.revision, 1);
    final duplicate = authority.apply(action, LocalDulaBasicActionReducer.reduce);
    expect(duplicate.type, LocalDulaSyncDecisionType.duplicate);
    expect(authority.snapshot.revision, 1);
  });

  test('M2.16 stale surrender cannot close or advance the match', () {
    final authority = LocalDulaMatchAuthority(_state(_match()));
    final stale = _surrender('player_a', revision: 4);
    final decision = authority.apply(stale, LocalDulaBasicActionReducer.reduce);
    expect(decision.type, LocalDulaSyncDecisionType.staleRevision);
    expect(authority.snapshot.revision, 0);
    expect(_decoded(authority.snapshot.state).matchOver, isFalse);
  });

  test('M2.16 surrender clears pending Guardian, trap, and selections', () {
    final match = _match()
      ..pendingTriggeredTrapInstanceId = 'trap-1'
      ..pendingTriggeredByBeingInstanceId = 'being-1'
      ..pendingReactiveTrapId = 'guardian_veil'
      ..pendingDirectAttackTargetPlayerId = 'player_b'
      ..pendingDirectAttackAttackerInstanceId = 'being-1'
      ..pendingDirectAttackAttackId = 'claw'
      ..selectedCoinBeingId = 'aswang'
      ..selectedBeingInstanceId = 'being-1'
      ..selectedTargetInstanceId = 'being-2'
      ..selectedAttackId = 'claw'
      ..selectedTargetZoneIndex = 4
      ..selectedTargetHexIndex = 24
      ..selectedTargetPlayerId = 'player_b'
      ..selectedTrapId = 'snare_wire';
    match.currentPlayerId = 'player_b';
    final state = LocalDulaBasicActionReducer.reduce(
      _state(match),
      _surrender('player_b'),
    );
    final closed = _decoded(state!);
    expect(closed.pendingTriggeredTrapInstanceId, isNull);
    expect(closed.pendingTriggeredByBeingInstanceId, isNull);
    expect(closed.pendingReactiveTrapId, isNull);
    expect(closed.hasPendingReactiveInterception, isFalse);
    expect(closed.selectedCoinBeingId, isNull);
    expect(closed.selectedBeingInstanceId, isNull);
    expect(closed.selectedTrapId, isNull);
    expect(closed.selectedTargetPlayerId, isNull);
  });

  test('M2.16 final surrender state survives snapshot wire round-trip', () {
    final terminalMatch = _match()..currentPlayerId = 'player_b';
    final authority = LocalDulaMatchAuthority(_state(terminalMatch));
    authority.apply(
      _surrender('player_b', actionId: 'rejoin-surrender'),
      LocalDulaBasicActionReducer.reduce,
    );
    final restored = LocalDulaAuthoritativeSnapshot.fromJson(
      authority.snapshot.toJson(),
    );
    final match = _decoded(restored.state);
    expect(restored.revision, 1);
    expect(restored.committedActionId, 'rejoin-surrender');
    expect(match.matchOver, isTrue);
    expect(match.winnerPlayerId, 'player_a');
    expect((restored.state['lastAction'] as Map)['kind'], 'surrender');
  });

  test('M2.16 Court uses network intent and authoritative shutdown', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('LocalDulaSyncActionKind.surrender'));
    expect(source, contains('RECONNECT TO THE HOST BEFORE SURRENDERING.'));
    expect(source, contains('_prepareAuthoritativeMatchClosure()'));
    expect(source, contains('_cancelLiveTurnTimer();'));
    expect(source, contains('_cancelNanaiDecisionTimer();'));
    expect(source, contains("widget.tutorialMode?'LEAVE HOW TO PLAY?'"));
    expect(source, contains('_liveMatch?.surrenderCurrentPlayer()'));
  });
}
