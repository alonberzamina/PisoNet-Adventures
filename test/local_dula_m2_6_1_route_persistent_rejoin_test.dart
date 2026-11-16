import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lobby_screen.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_sync.dart';

Future<void> _waitUntil(bool Function() condition) async {
  final limit = DateTime.now().add(const Duration(seconds: 10));
  while (!condition()) {
    if (DateTime.now().isAfter(limit)) {
      throw TimeoutException('Route-persistent Local Dula rejoin timed out.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('Join route recreation retains Diego identity and revision', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final subscriptions = <StreamSubscription<String>>[];
    var connections = 0;
    String? rejoinToken;
    int? rejoinRevision;

    final serverSubscription = server.listen((socket) {
      connections++;
      final connectionNumber = connections;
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
          rejoinToken = message['resumeToken'] as String?;
          rejoinRevision = message['knownRevision'] as int?;
        }
        socket.write('${jsonEncode(<String, Object?>{
          'type': 'helloAck',
          'protocol': LocalDulaLanSession.protocolName,
          'version': LocalDulaLanSession.protocolVersion,
          'roomCode': 'W7G9CT',
          'resumeToken': 'route-safe-diego-token',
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
          revision: connectionNumber == 1 ? 1 : 2,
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

    final original = LocalDulaSessionRegistry.acquire(LocalDulaRole.join);
    addTearDown(() async {
      await original.abandonPreservedMatch();
      LocalDulaSessionRegistry.releaseIfUnstarted(
        LocalDulaRole.join,
        original,
      );
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      await serverSubscription.cancel();
      await server.close();
    });

    await original.joinHost(
      player: const LocalDulaPlayerManifest(
        name: 'DIEGO',
        trayCount: 12,
        trayFingerprint: 'diego-tray',
        summoningDevice: 'bisig',
      ),
      address: InternetAddress.loopbackIPv4.address,
      port: server.port,
      code: 'W7G9CT',
    );
    await _waitUntil(() => original.hasPreservedMatch && !original.isConnected);

    final recreated = LocalDulaSessionRegistry.acquire(LocalDulaRole.join);
    expect(identical(recreated, original), isTrue);
    expect(recreated.matchRevision, 1);

    await recreated.rejoinPreservedMatch();
    await _waitUntil(
      () => recreated.preservedRecoveryReady && recreated.matchRevision == 2,
    );
    expect(rejoinToken, 'route-safe-diego-token');
    expect(rejoinRevision, 1);
  });

  test('lobby source does not rediscover over a restored match', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    expect(source, contains('_activeRole = widget.role'));
    expect(source, contains('LocalDulaSessionRegistry.acquire(_activeRole)'));
    expect(source, contains('_restoredPreservedSession = session.matchStarted'));
    expect(source, contains('if (_restoredPreservedSession)'));
    expect(source, contains('requestPreservedMatchRecovery()'));
    expect(source, contains('releaseIfUnstarted(_activeRole, session)'));
    expect(source, contains('_activeRole = LocalDulaRole.host'));
  });
}
