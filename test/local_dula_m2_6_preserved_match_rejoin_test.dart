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
      throw TimeoutException('Preserved Local Dula rejoin timed out.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('Diego manually rejoins with the preserved token and revision', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final subscriptions = <StreamSubscription<String>>[];
    var connectionCount = 0;
    String? resumedToken;
    int? resumedRevision;

    final serverSubscription = server.listen((socket) {
      connectionCount++;
      final connectionNumber = connectionCount;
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
        if (connectionNumber == 2) {
          resumedToken = message['resumeToken'] as String?;
          resumedRevision = message['knownRevision'] as int?;
        }
        socket.write('${jsonEncode(<String, Object?>{
          'type': 'helloAck',
          'protocol': LocalDulaLanSession.protocolName,
          'version': LocalDulaLanSession.protocolVersion,
          'roomCode': 'WAEGJA',
          'resumeToken': 'diego-preserved-identity',
          'resuming': connectionNumber == 2,
          'court': 'siquijor_hex_15',
          'player': const LocalDulaPlayerManifest(
            name: 'MAYA',
            trayCount: 12,
            trayFingerprint: 'maya-tray',
            summoningDevice: 'bisig',
          ).toJson(),
        })}\n');
        final snapshot = LocalDulaAuthoritativeSnapshot(
          revision: connectionNumber == 1 ? 7 : 8,
          state: <String, Object?>{
            'courtId': 'siquijor_hex_15',
            'match': <String, Object?>{'currentPlayerId': 'player_a'},
            'battleTray': <String, int>{'being:aswang': 1},
          },
        );
        socket.write('${jsonEncode(<String, Object?>{
          'type': 'matchSnapshot',
          'syncVersion': LocalDulaLanSession.matchSyncVersion,
          'snapshot': snapshot.toJson(),
          if (connectionNumber == 2) 'recovery': true,
        })}\n');
        await socket.flush();
        if (connectionNumber == 1) {
          await Future<void>.delayed(const Duration(milliseconds: 80));
          socket.destroy();
        }
      });
      subscriptions.add(subscription);
    });

    final session = LocalDulaLanSession();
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
      code: 'WAEGJA',
    );

    await _waitUntil(
      () => session.hasPreservedMatch && !session.isConnected,
    );
    expect(session.matchRevision, 7);
    await session.rejoinPreservedMatch();
    await _waitUntil(() => session.isConnected && session.matchRevision == 8);

    expect(connectionCount, 2);
    expect(resumedToken, 'diego-preserved-identity');
    expect(resumedRevision, 7);
    expect(
      session.courtConnectionLabel,
      anyOf('SYNC RESTORED', 'SYNC ACTIVE'),
    );
  });
}
