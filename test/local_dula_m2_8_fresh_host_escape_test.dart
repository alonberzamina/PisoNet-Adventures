import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lobby_screen.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

void main() {
  test('retained Join session can be promoted to the Host registry', () async {
    final session = LocalDulaSessionRegistry.acquire(LocalDulaRole.join);

    await LocalDulaSessionRegistry.reassign(
      LocalDulaRole.join,
      LocalDulaRole.host,
      session,
    );

    expect(
      LocalDulaSessionRegistry.acquire(LocalDulaRole.host),
      same(session),
    );
    LocalDulaSessionRegistry.releaseIfUnstarted(
      LocalDulaRole.host,
      session,
    );
  });

  test('abandoned recovery state can become a clean host room', () async {
    final session = LocalDulaLanSession()
      ..role = LocalDulaRole.join
      ..phase = LocalDulaPhase.disconnected
      ..localPlayer = const LocalDulaPlayerManifest(
        name: 'DIEGO',
        trayCount: 12,
        trayFingerprint: 'diego-tray',
        summoningDevice: 'bisig',
      )
      ..peerPlayer = const LocalDulaPlayerManifest(
        name: 'MAYA',
        trayCount: 12,
        trayFingerprint: 'maya-tray',
        summoningDevice: 'bisig',
      )
      ..roomCode = 'OLDULA'
      ..hostAddress = InternetAddress.loopbackIPv4.address
      ..hostPort = 46323
      ..selectedCourt = 'siquijor_hex_15'
      ..localCourtConfirmed = true
      ..peerCourtConfirmed = true
      ..localReady = true
      ..peerReady = true
      ..errorMessage = 'This device cannot resume the preserved match.'
      ..matchSnapshot = LocalDulaAuthoritativeSnapshot(
        revision: 8,
        state: <String, Object?>{
          'courtId': 'siquijor_hex_15',
          'currentPlayerId': 'player_b',
        },
      )
      ..pendingRemoteActions.add(
        const LocalDulaSyncAction(
          actionId: 'old-action',
          playerId: 'player_b',
          expectedRevision: 8,
          kind: LocalDulaSyncActionKind.pass,
          payload: <String, Object?>{},
        ),
      );
    addTearDown(() async {
      await session.close();
      session.dispose();
    });

    await session.abandonPreservedMatch();

    expect(session.role, isNull);
    expect(session.phase, LocalDulaPhase.idle);
    expect(session.matchSnapshot, isNull);
    expect(session.matchRevision, -1);
    expect(session.roomCode, isNull);
    expect(session.hostAddress, isNull);
    expect(session.hostPort, isNull);
    expect(session.selectedCourt, isNull);
    expect(session.pendingRemoteActions, isEmpty);
    expect(session.errorMessage, isNull);

    await session.startHosting(
      player: const LocalDulaPlayerManifest(
        name: 'MAYA',
        trayCount: 12,
        trayFingerprint: 'same-device-tray',
        summoningDevice: 'bisig',
      ),
      fixedRoomCode: 'FRESH8',
      enableDiscovery: false,
    );

    expect(session.role, LocalDulaRole.host);
    expect(session.phase, LocalDulaPhase.hosting);
    expect(session.localPlayer?.name, 'MAYA');
    expect(session.roomCode, 'FRESH8');
    expect(session.hostPort, isNotNull);
    expect(session.matchSnapshot, isNull);
    expect(session.matchRevision, -1);
    expect(session.hasPreservedMatch, isFalse);
  });

  test('lobby exposes a guarded fresh-host recovery escape', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(lobby, contains('START A NEW LOCAL DULA'));
    expect(lobby, contains('KEEP SAVED MATCH'));
    expect(lobby, contains('START NEW DULA'));
    expect(lobby, contains('ABANDON MATCH recovery'));
    expect(lobby, contains('await session.abandonPreservedMatch()'));
    expect(lobby, contains('LocalDulaSessionRegistry.reassign('));
    expect(lobby, contains('_activeRole = LocalDulaRole.host'));
    expect(lobby, contains('await session.startHosting(player: _manifest)'));
    expect(lobby, contains("id: 'siquijor_hex_15'"));
    expect(lobby, contains("id: 'court_16_davao_region'"));
  });
}
