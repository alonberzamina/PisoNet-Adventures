import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_rules.dart';

void main() {
  test('M2.21.7.7 discovery announce derives tray format from Match Settings',
      () async {
    final host = LocalDulaLanSession(discoveryPort: 42577);
    final client = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(() async {
      client.close();
      await host.close();
    });

    const tray = <String, int>{
      'being:aswang': 2,
      'being:duwende': 2,
      'being:tiyanak': 2,
      'being:kapre': 2,
      'being:sirena': 2,
      'being:tikbalang': 2,
    };

    final player = LocalDulaPlayerManifest(
      name: 'MAYA',
      trayCount: 12,
      trayFingerprint: LocalDulaLanSession.fingerprintTray(tray),
      summoningDevice: 'bisig',
      trayFormat: LocalDulaTrayFormat.full12,
      tray: tray,
      trayValid: true,
    );

    await host.startHosting(
      player: player,
      matchRules: LocalDulaMatchRules.defaults.copyWith(
        battleTrayCoinLimit: 12,
      ),
      courtId: 'siquijor_hex_15',
      fixedRoomCode: 'M2177A',
      enableDiscovery: true,
    );

    final response = Completer<Map<String, dynamic>>();
    late final StreamSubscription<RawSocketEvent> sub;
    sub = client.listen((event) {
      if (event != RawSocketEvent.read) return;
      final datagram = client.receive();
      if (datagram == null || response.isCompleted) return;
      final decoded = jsonDecode(utf8.decode(datagram.data));
      if (decoded is Map && decoded['type'] == 'announce') {
        response.complete(Map<String, dynamic>.from(decoded));
      }
    });
    addTearDown(sub.cancel);

    final request = utf8.encode(jsonEncode({
      'protocol': LocalDulaLanSession.protocolName,
      'version': LocalDulaLanSession.protocolVersion,
      'type': 'discover',
    }));

    client.send(
      request,
      InternetAddress.loopbackIPv4,
      42577,
    );

    final announce = await response.future.timeout(
      const Duration(seconds: 2),
    );

    expect(announce['trayFormat'], LocalDulaTrayFormat.full12.name);
    expect(announce['court'], 'siquijor_hex_15');
    expect(announce['roomCode'], 'M2177A');
  });

  test('M2.21.7.7 source keeps the single legacy announce packet', () {
    final source = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(compact, contains("'type':'announce'"));
    expect(compact, isNot(contains("'type':'announceContract'")));
    expect(
      compact,
      contains(
        "'trayFormat':LocalDulaTrayFormat.values.firstWhere((value)=>value.capacity==_advertisedMatchRules.battleTrayCoinLimit,).name",
      ),
    );
  });
}
