import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'aswang': 2, 'duwende': 2},
      trapTrayQuantities: const <String, int>{'snare_wire': 2},
      powerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    );

Map<String, Object?> _state(
  DulaMatchController match, {
  required int number,
  required int seconds,
}) =>
    <String, Object?>{
      'matchNumber': number,
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': seconds,
    };

LocalDulaLanSession _endedHost({
  required int number,
  required int revision,
  required int seconds,
}) {
  final ended = _match();
  expect(ended.surrenderPlayer('player_a').ok, isTrue);
  return LocalDulaLanSession()
    ..role = LocalDulaRole.host
    ..phase = LocalDulaPhase.connected
    ..battleStartAuthorized = true
    ..authoritativeTurnSeconds = seconds
    ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: revision,
      state: _state(ended, number: number, seconds: seconds),
      committedActionId: 'ended-$number',
    );
}

void _agree(LocalDulaLanSession host) {
  expect(host.requestRematch(), isTrue);
  host.peerRematchRequested = true;
  expect(host.canHostBeginRematch, isTrue);
}

void main() {
  test('M2.19 two consecutive rematches remain monotonic and fresh', () {
    final host = _endedHost(number: 1, revision: 8, seconds: 7);
    _agree(host);
    final firstFresh = _match();
    expect(
      host.beginAuthoritativeRematch(
        _state(firstFresh, number: 1, seconds: 180)..remove('matchNumber'),
      ),
      isTrue,
    );
    expect(host.matchNumber, 2);
    expect(host.matchRevision, 9);
    expect(host.authoritativeTurnSeconds, 180);
    expect(host.authoritativeTurnSequence, 0);

    final secondEnded = _match();
    expect(secondEnded.surrenderPlayer('player_a').ok, isTrue);
    host.matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: 15,
      state: _state(secondEnded, number: 2, seconds: 31),
      committedActionId: 'ended-2',
    );
    _agree(host);
    expect(
      host.beginAuthoritativeRematch(
        _state(_match(), number: 2, seconds: 180)..remove('matchNumber'),
      ),
      isTrue,
    );
    expect(host.matchNumber, 3);
    expect(host.matchRevision, 16);
    expect(host.matchSnapshot!.committedActionId, 'rematch-3');
    expect(host.localRematchRequested, isFalse);
    expect(host.peerRematchRequested, isFalse);
  });

  test('M2.19 rematch replaces terminal decisions and temporary selections', () {
    final host = _endedHost(number: 1, revision: 3, seconds: 4);
    _agree(host);
    final fresh = _match();
    expect(
      host.beginAuthoritativeRematch(
        _state(fresh, number: 1, seconds: 180)..remove('matchNumber'),
      ),
      isTrue,
    );
    final restored = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(host.matchSnapshot!.state['match']! as Map),
    );
    expect(restored.matchOver, isFalse);
    expect(restored.winnerPlayerId, isNull);
    expect(restored.hasPendingReactiveInterception, isFalse);
    expect(restored.pendingTriggeredTrapInstanceId, isNull);
    expect(restored.selectedBeingInstanceId, isNull);
    expect(restored.selectedTargetPlayerId, isNull);
    expect(restored.deployedTraps, isEmpty);
    expect(host.battleStartAuthorized, isFalse);
  });

  test('M2.19 delayed rematch envelopes are match and revision guarded', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    expect(source, contains("message['matchNumber'] == matchNumber"));
    expect(source, contains("message['completedRevision'] == current.revision"));
    expect(source, contains('completedFingerprint'));
    expect(source, contains('pendingRemoteActions.clear();'));
    expect(source, contains('_receivedActionIds.clear();'));
    expect(source, contains('_committedActionIds.clear();'));
  });

  test('M2.19 healthy sync banner is hidden but recovery remains visible', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('bool get _showLocalDulaSyncStatus'));
    expect(source, contains("session.courtConnectionLabel=='SYNC RESTORED'"));
    expect(source, contains('if(_isNetworkCourt && _showLocalDulaSyncStatus)'));
    expect(source, contains('RECONNECTING… COURT STATE IS SAFE'));
    expect(source, contains('CONNECTION LOST · MATCH PRESERVED'));
    expect(source, isNot(contains("'LOCAL DULA · \${widget.localDulaSession!.role")));
  });

  test('M2.19 Court guards surrender before opening confirmation', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final turnGuard = source.indexOf(
      '_liveMatch?.currentPlayerId!=networkSession?.localMatchPlayerId',
    );
    final dialog = source.indexOf('final confirmed=await showDialog<bool>');
    expect(turnGuard, greaterThan(-1));
    expect(dialog, greaterThan(turnGuard));
    expect(source, contains('SURRENDER IS AVAILABLE ONLY ON YOUR TURN.'));
  });
}
