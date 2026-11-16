import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

Future<void> _waitUntil(bool Function() condition) async {
  final limit = DateTime.now().add(const Duration(seconds: 10));
  while (!condition()) {
    if (DateTime.now().isAfter(limit)) {
      throw TimeoutException('Local Dula recovery did not complete.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
}

void main() {
  test('join reconnects and restores the latest host revision', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final subscriptions = <StreamSubscription<String>>[];
    var acceptedConnections = 0;
    var sawResumeToken = false;
    var sawKnownRevision = false;
    final serverSubscription = server.listen((socket) {
      acceptedConnections++;
      final connectionNumber = acceptedConnections;
      final subscription = socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) async {
        final message = Map<String, dynamic>.from(jsonDecode(line) as Map);
        if (message['type'] == 'ping') {
          socket.write('${jsonEncode(<String, Object?>{'type': 'pong'})}\n');
          return;
        }
        if (message['type'] != 'hello') return;
        if (connectionNumber > 1) {
          sawResumeToken = (message['resumeToken'] as String?)?.isNotEmpty ?? false;
          sawKnownRevision = message['knownRevision'] == 3;
        }
        socket.write('${jsonEncode(<String, Object?>{
          'type': 'helloAck',
          'protocol': LocalDulaLanSession.protocolName,
          'version': LocalDulaLanSession.protocolVersion,
          'roomCode': 'ABC234',
          'resumeToken': 'test-resume-token',
          'resuming': connectionNumber > 1,
          'court': 'court_15_siquijor',
          'player': const LocalDulaPlayerManifest(
            name: 'MAYA',
            trayCount: 12,
            trayFingerprint: 'host-tray',
            summoningDevice: 'bisig',
          ).toJson(),
        })}\n');
        final snapshot = LocalDulaAuthoritativeSnapshot(
          revision: connectionNumber == 1 ? 3 : 4,
          state: <String, Object?>{
            'marker': connectionNumber == 1 ? 'preserved' : 'recovered',
            'currentPlayerId': 'player_a',
          },
        );
        socket.write('${jsonEncode(<String, Object?>{
          'type': 'matchSnapshot',
          'syncVersion': LocalDulaLanSession.matchSyncVersion,
          'snapshot': snapshot.toJson(),
          if (connectionNumber > 1) 'recovery': true,
        })}\n');
        await socket.flush();
        if (connectionNumber == 1) {
          await Future<void>.delayed(const Duration(milliseconds: 120));
          socket.destroy();
        }
      });
      subscriptions.add(subscription);
    });

    final session = LocalDulaLanSession();
    var sawReconnecting = false;
    session.addListener(() {
      sawReconnecting = sawReconnecting || session.isReconnecting;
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
        trayFingerprint: 'join-tray',
        summoningDevice: 'bisig',
      ),
      address: InternetAddress.loopbackIPv4.address,
      port: server.port,
      code: 'ABC234',
    );

    await _waitUntil(() => session.matchRevision == 4 && session.isConnected);
    expect(acceptedConnections, greaterThanOrEqualTo(2));
    expect(sawReconnecting, isTrue);
    expect(sawResumeToken, isTrue);
    expect(sawKnownRevision, isTrue);
    expect(session.matchSnapshot?.state['marker'], 'recovered');
    expect(
      session.courtConnectionLabel,
      anyOf('SYNC RESTORED', 'SYNC ACTIVE'),
    );
  });
}
