import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

Future<void> _waitUntil(
  bool Function() condition, [
  String phase = 'desync recovery',
]) async {
  final limit = DateTime.now().add(const Duration(seconds: 10));
  while (!condition()) {
    if (DateTime.now().isAfter(limit)) {
      throw TimeoutException('Local Dula $phase timed out.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Map<String, Object?> _state(
  String marker, {
  String currentPlayerId = 'player_b',
}) =>
    <String, Object?>{
      'courtId': 'siquijor_hex_15',
      'currentPlayerId': currentPlayerId,
      'marker': marker,
      'match': <String, Object?>{'round': 3, 'marker': marker},
      'battleTray': <String, int>{'being:aswang': 1},
      'turnSeconds': 144,
    };

void main() {
  test('state fingerprint is deterministic across map insertion order', () {
    final first = <String, Object?>{
      'b': <String, Object?>{'y': 2, 'x': 1},
      'a': <Object?>[true, 4, 'dula'],
    };
    final second = <String, Object?>{
      'a': <Object?>[true, 4, 'dula'],
      'b': <String, Object?>{'x': 1, 'y': 2},
    };
    expect(
      LocalDulaLanSession.fingerprintState(first),
      LocalDulaLanSession.fingerprintState(second),
    );
  });

  test('Maya heartbeat repairs Diego same-revision state drift', () async {
    final host = LocalDulaLanSession();
    final join = LocalDulaLanSession();
    addTearDown(() async {
      await join.close();
      await host.close();
    });

    await host.startHosting(
      player: const LocalDulaPlayerManifest(
        name: 'MAYA',
        trayCount: 12,
        trayFingerprint: 'maya-tray',
        summoningDevice: 'bisig',
      ),
      fixedRoomCode: 'SYNC27',
      enableDiscovery: false,
    );
    await join.joinHost(
      player: const LocalDulaPlayerManifest(
        name: 'DIEGO',
        trayCount: 12,
        trayFingerprint: 'diego-tray',
        summoningDevice: 'bisig',
      ),
      address: InternetAddress.loopbackIPv4.address,
      port: host.hostPort!,
      code: 'SYNC27',
    );
    await _waitUntil(
      () => host.isConnected && join.isConnected,
      'heartbeat test connection',
    );

    host.matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: 0,
      state: _state('seed'),
    );
    host.publishAuthoritativeSnapshot(_state('authoritative'));
    await _waitUntil(
      () => host.matchRevision == 1 &&
          join.matchRevision == 1 &&
          host.canSubmitMatchActions &&
          join.canSubmitMatchActions,
      'initial authoritative snapshot agreement',
    );

    join.matchSnapshot = LocalDulaAuthoritativeSnapshot(
      revision: 1,
      state: _state('tampered-on-diego'),
    );
    await _waitUntil(
      () => join.matchSnapshot?.state['marker'] == 'authoritative' &&
          host.matchRevision == join.matchRevision &&
          host.canSubmitMatchActions &&
          join.canSubmitMatchActions,
      'same-revision heartbeat repair',
    );
    expect(
      join.verifiedStateFingerprint,
      LocalDulaLanSession.fingerprintState(host.matchSnapshot!.state),
    );
  });

  test('host commits once and rejects duplicate and delayed actions', () {
    final host = LocalDulaLanSession()
      ..role = LocalDulaRole.host
      ..phase = LocalDulaPhase.connected
      ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
        revision: 4,
        state: _state(
          'authoritative',
          currentPlayerId: 'player_a',
        ),
      );
    addTearDown(host.dispose);

    final acceptedAction = host.submitMatchAction(
      LocalDulaSyncActionKind.pass,
    );
    expect(acceptedAction, isNotNull);
    final accepted = host.commitNextPendingAction(
      (state, _) => Map<String, Object?>.from(state),
    );
    expect(accepted?.accepted, isTrue);
    expect(host.matchRevision, 5);

    host.pendingRemoteActions.add(acceptedAction!);
    final duplicate = host.commitNextPendingAction(
      (state, _) => Map<String, Object?>.from(state),
    );
    expect(duplicate?.type, LocalDulaSyncDecisionType.duplicate);
    expect(host.matchRevision, 5);

    host.pendingRemoteActions.add(
      const LocalDulaSyncAction(
        actionId: 'player_a-delayed-rev-4',
        playerId: 'player_a',
        expectedRevision: 4,
        kind: LocalDulaSyncActionKind.pass,
        payload: <String, Object?>{},
      ),
    );
    final delayed = host.commitNextPendingAction(
      (state, _) => Map<String, Object?>.from(state),
    );
    expect(delayed?.type, LocalDulaSyncDecisionType.staleRevision);
    expect(host.matchRevision, 5);
  });

  test('host rejects a Maya action during Diego turn', () {
    final host = LocalDulaLanSession()
      ..role = LocalDulaRole.host
      ..phase = LocalDulaPhase.connected
      ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
        revision: 4,
        state: _state('diego-turn'),
      );
    addTearDown(host.dispose);

    expect(
      host.submitMatchAction(LocalDulaSyncActionKind.pass),
      isNull,
    );
    expect(host.matchRevision, 4);
    expect(host.pendingRemoteActions, isEmpty);
  });

  test('same-revision mismatch locks input and recovers from Maya', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final subscriptions = <StreamSubscription<String>>[];
    late Socket peer;
    var recoveryRequested = false;

    final serverSubscription = server.listen((socket) {
      peer = socket;
      final subscription = socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
        final message = Map<String, dynamic>.from(jsonDecode(line) as Map);
        if (message['type'] == 'ping') {
          socket.write('${jsonEncode(<String, Object?>{
            'type': 'pong',
            'revision': 1,
            'stateFingerprint': LocalDulaLanSession.fingerprintState(
              _state('initial'),
            ),
          })}\n');
          return;
        }
        if (message['type'] == 'hello') {
          socket.write('${jsonEncode(<String, Object?>{
            'type': 'helloAck',
            'protocol': LocalDulaLanSession.protocolName,
            'version': LocalDulaLanSession.protocolVersion,
            'roomCode': 'SYNC27',
            'resumeToken': 'm2-7-token',
            'court': 'siquijor_hex_15',
            'player': const LocalDulaPlayerManifest(
              name: 'MAYA',
              trayCount: 12,
              trayFingerprint: 'maya-tray',
              summoningDevice: 'bisig',
            ).toJson(),
          })}\n');
          final initial = LocalDulaAuthoritativeSnapshot(
            revision: 1,
            state: _state('initial'),
          );
          socket.write('${jsonEncode(<String, Object?>{
            'type': 'matchSnapshot',
            'syncVersion': LocalDulaLanSession.matchSyncVersion,
            'stateFingerprint': LocalDulaLanSession.fingerprintState(
              initial.state,
            ),
            'snapshot': initial.toJson(),
          })}\n');
          return;
        }
        if (message['type'] == 'matchSnapshotRequest') {
          recoveryRequested = true;
          final recovered = LocalDulaAuthoritativeSnapshot(
            revision: 2,
            state: _state('recovered'),
          );
          socket.write('${jsonEncode(<String, Object?>{
            'type': 'matchSnapshot',
            'syncVersion': LocalDulaLanSession.matchSyncVersion,
            'stateFingerprint': LocalDulaLanSession.fingerprintState(
              recovered.state,
            ),
            'snapshot': recovered.toJson(),
            'recovery': true,
          })}\n');
        }
      });
      subscriptions.add(subscription);
    });

    final session = LocalDulaLanSession();
    var sawLockedInput = false;
    session.addListener(() {
      sawLockedInput = sawLockedInput ||
          (session.syncIntegrityUncertain &&
              !session.canSubmitMatchActions);
    });
    addTearDown(() async {
      await session.close();
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      await serverSubscription.cancel();
      await server.close();
    });

    await session.joinHost(
      player: const LocalDulaPlayerManifest(
        name: 'DIEGO',
        trayCount: 12,
        trayFingerprint: 'diego-tray',
        summoningDevice: 'bisig',
      ),
      address: InternetAddress.loopbackIPv4.address,
      port: server.port,
      code: 'SYNC27',
    );
    await _waitUntil(() => session.matchRevision == 1 && session.isConnected);

    final mismatched = LocalDulaAuthoritativeSnapshot(
      revision: 1,
      state: _state('same-revision-but-different'),
    );
    peer.write('${jsonEncode(<String, Object?>{
      'type': 'matchSnapshot',
      'syncVersion': LocalDulaLanSession.matchSyncVersion,
      'stateFingerprint': LocalDulaLanSession.fingerprintState(
        mismatched.state,
      ),
      'snapshot': mismatched.toJson(),
    })}\n');

    await _waitUntil(() => recoveryRequested);
    expect(sawLockedInput, isTrue);
    await _waitUntil(
      () => session.matchRevision == 2 && !session.syncIntegrityUncertain,
    );
    expect(session.matchSnapshot?.state['marker'], 'recovered');
    expect(session.canSubmitMatchActions, isTrue);
    expect(session.courtConnectionLabel, 'SYNC RESTORED');
  });

  test('M2.7 locks revision gaps and duplicate intents by contract', () {
    final session = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/dula/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(session, contains('incoming.revision > current.revision + 1'));
    expect(session, contains('_committedActionIds.contains(action.actionId)'));
    expect(session, contains("'type': 'matchSnapshotAck'"));
    expect(session, contains("'expectedFingerprint': fingerprintState"));
    expect(session, contains("'stateFingerprint': fingerprintState"));
    expect(session, contains("'SYNC CHECK'"));
    expect(session, contains("'RECOVERING STATE'"));
    expect(session, contains("'SYNC RESTORED'"));
    expect(court, contains('session.canSubmitMatchActions'));
    expect(court, contains('syncIntegrityUncertain'));
  });
}
