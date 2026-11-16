import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';

Future<void> _waitUntil(bool Function() condition) async {
  final limit = DateTime.now().add(const Duration(seconds: 10));
  while (!condition()) {
    if (DateTime.now().isAfter(limit)) {
      throw TimeoutException('Host lifecycle control timed out.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('Host ending a Dula releases Diego without reconnecting', () async {
    final host = LocalDulaLanSession();
    final join = LocalDulaLanSession();
    addTearDown(() async {
      await join.close();
      await host.close();
      join.dispose();
      host.dispose();
    });

    await host.startHosting(
      player: const LocalDulaPlayerManifest(
        name: 'MAYA',
        trayCount: 12,
        trayFingerprint: 'maya-tray',
        summoningDevice: 'bisig',
      ),
      fixedRoomCode: 'ENDM10',
      enableDiscovery: false,
    );
    await join.joinHost(
      player: const LocalDulaPlayerManifest(
        name: 'DIEGO',
        trayCount: 12,
        trayFingerprint: 'diego-tray',
        summoningDevice: 'bisig',
      ),
      address: '127.0.0.1',
      port: host.hostPort!,
      code: 'ENDM10',
    );
    await _waitUntil(() => host.isConnected && join.isConnected);

    await host.endHostedDula();
    await _waitUntil(
      () => join.phase == LocalDulaPhase.disconnected &&
          join.errorMessage?.startsWith('HOST ENDED THIS DULA') == true,
    );

    expect(host.role, isNull);
    expect(host.phase, LocalDulaPhase.idle);
    expect(join.role, LocalDulaRole.join);
    expect(join.isReconnecting, isFalse);
    expect(join.hasPreservedMatch, isFalse);
    expect(join.matchSnapshot, isNull);
  });

  test('ended Host can immediately create a clean replacement room', () async {
    final host = LocalDulaLanSession();
    addTearDown(() async {
      await host.close();
      host.dispose();
    });

    await host.startHosting(
      player: const LocalDulaPlayerManifest(
        name: 'MAYA',
        trayCount: 12,
        trayFingerprint: 'maya-tray',
        summoningDevice: 'bisig',
      ),
      fixedRoomCode: 'OLDM10',
      enableDiscovery: false,
    );
    await host.endHostedDula();
    await host.startHosting(
      player: const LocalDulaPlayerManifest(
        name: 'MAYA',
        trayCount: 12,
        trayFingerprint: 'maya-tray',
        summoningDevice: 'bisig',
      ),
      fixedRoomCode: 'NEWM10',
      enableDiscovery: false,
    );

    expect(host.role, LocalDulaRole.host);
    expect(host.phase, LocalDulaPhase.hosting);
    expect(host.roomCode, 'NEWM10');
    expect(host.hostPort, isNotNull);
    expect(host.matchSnapshot, isNull);
    expect(host.matchRevision, -1);
  });

  test('Host lobby exposes restart and leave controls with confirmation', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains('HOST ROOM CONTROLS'));
    expect(source, contains('CLOSE & CREATE NEW ROOM'));
    expect(source, contains('LEAVE LOCAL DULA'));
    expect(source, contains('CREATE A FRESH HOST ROOM?'));
    expect(source, contains('KEEP CURRENT ROOM'));
    expect(source, contains('CREATE FRESH ROOM'));
    expect(source, contains('STAY AS HOST'));
    expect(source, contains('await session.endHostedDula()'));
  });
}
