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

const _tray = <String, int>{
  'being:aswang': 2,
  'being:duwende': 2,
  'trap:snare_wire': 2,
  'power:ipo_ipo': 1,
};

Map<String, Object?> _state(DulaMatchController match, {int number = 1}) =>
    <String, Object?>{
      'matchNumber': number,
      'courtId': HexEngagementRules.courtId,
      'match': DulaMatchSnapshotCodec.encode(match),
      'battleTray': _tray,
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': 93,
    };

LocalDulaLanSession _terminalSession(LocalDulaRole role) {
  final ended = _match();
  expect(ended.surrenderPlayer('player_a').ok, isTrue);
  return LocalDulaLanSession()
    ..role = role
    ..phase = LocalDulaPhase.connected
    ..battleStartAuthorized = true
    ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: 4,
      state: _state(ended),
      committedActionId: 'surrender-final',
    );
}

void main() {
  test('M2.17 either physical role may request a terminal rematch', () {
    for (final role in LocalDulaRole.values) {
      final session = _terminalSession(role);
      expect(session.canRequestRematch, isTrue);
      expect(session.requestRematch(), isTrue);
      expect(session.localRematchRequested, isTrue);
      expect(session.matchRevision, 4);
      expect(session.requestRematch(), isFalse);
    }
  });

  test('M2.17 rematch cannot be requested before end or while disconnected', () {
    final active = LocalDulaLanSession()
      ..role = LocalDulaRole.host
      ..phase = LocalDulaPhase.connected
      ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
        revision: 2,
        state: _state(_match()),
      );
    expect(active.canRequestRematch, isFalse);
    expect(active.requestRematch(), isFalse);

    final disconnected = _terminalSession(LocalDulaRole.join)
      ..phase = LocalDulaPhase.disconnected;
    expect(disconnected.requestRematch(), isFalse);
  });

  test('M2.17 crossed requests produce exactly one fresh host snapshot', () {
    final host = _terminalSession(LocalDulaRole.host);
    expect(host.requestRematch(), isTrue);
    host.peerRematchRequested = true;
    expect(host.canHostBeginRematch, isTrue);

    final fresh = _match();
    final started = host.beginAuthoritativeRematch(
      _state(fresh, number: 1)..remove('matchNumber'),
    );
    expect(started, isTrue);
    expect(host.matchRevision, 5);
    expect(host.matchNumber, 2);
    expect(host.matchSnapshot!.committedActionId, 'rematch-2');
    expect(host.authoritativeTurnSeconds, 93);
    expect(host.authoritativeTurnSequence, 0);
    expect(host.battleStartAuthorized, isFalse);
    expect(host.localCourtRuntimeReady, isFalse);
    expect(host.peerCourtRuntimeReady, isFalse);
    expect(host.localRematchRequested, isFalse);
    expect(host.peerRematchRequested, isFalse);
    expect(
      DulaMatchSnapshotCodec.decode(
        Map<String, dynamic>.from(host.matchSnapshot!.state['match']! as Map),
      ).matchOver,
      isFalse,
    );
    expect(host.beginAuthoritativeRematch(_state(_match())), isFalse);
    expect(host.matchRevision, 5);
  });

  test('M2.17 accept and decline remain explicit responder decisions', () {
    final accepted = _terminalSession(LocalDulaRole.join)
      ..peerRematchRequested = true;
    expect(accepted.respondToRematch(true), isTrue);
    expect(accepted.localRematchRequested, isTrue);
    expect(accepted.peerRematchRequested, isTrue);

    final declined = _terminalSession(LocalDulaRole.join)
      ..peerRematchRequested = true;
    expect(declined.respondToRematch(false), isTrue);
    expect(declined.localRematchRequested, isFalse);
    expect(declined.peerRematchRequested, isFalse);
    expect(declined.rematchDeclined, isTrue);
  });

  test('M2.17 protocol scopes rematch, intro, and clock to match number', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    expect(source, contains("'type': 'rematchRequest'"));
    expect(source, contains("'type': 'rematchResponse'"));
    expect(source, contains("'matchNumber': matchNumber"));
    expect(source, contains("message['matchNumber'] == matchNumber"));
    expect(source, contains(r"'rematch-${matchNumber + 1}'"));
    expect(source, contains('_sendMatchSnapshot();'));
  });

  test('M2.17 Local Dula victory UI negotiates instead of local restart', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains("networkRematch?'REMATCH':'PLAY AGAIN'"));
    expect(source, contains('REMATCH REQUESTED · WAITING FOR OPPONENT'));
    expect(source, contains('WANTS A REMATCH'));
    expect(source, contains('REMATCH DECLINED'));
    expect(source, contains('_beginHostAuthoritativeRematch()'));
    expect(source, contains('session?.markCourtRuntimeReady();'));
    expect(
      source,
      contains('_isNetworkCourt\n                    ?_requestNetworkRematch'),
    );
  });
}
