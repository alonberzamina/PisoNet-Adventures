import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lobby_screen.dart';

const hostPlayer = LocalDulaPlayerManifest(
  name: 'MAYA',
  trayCount: 12,
  trayFingerprint: 'maya-tray',
  summoningDevice: 'Lakan Parol',
);

const joiningPlayer = LocalDulaPlayerManifest(
  name: 'DIEGO',
  trayCount: 12,
  trayFingerprint: 'diego-tray',
  summoningDevice: 'Bantay Shell',
);

Future<void> _waitFor(bool Function() condition, [String phase='LAN state']) async {
  final deadline = DateTime.now().add(const Duration(seconds: 8));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for Local Dula $phase.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  testWidgets('M1 host lobby is responsive on phone portrait', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      AppStateScope(
        state: AppState(),
        child: MaterialApp(
          home: LocalDulaLobbyScreen.host(
            courtSelector: (_) async => 'SIQUIJOR',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('HOST MATCH SETUP'), findsOneWidget);
    expect(find.text('BATTLE TRAY COIN LIMIT'), findsOneWidget);
    expect(find.text('CREATE ROOM'), findsOneWidget);
    expect(find.text('SHARE THIS ROOM'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('M1 join lobby is responsive on tablet landscape', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      AppStateScope(
        state: AppState(),
        child: const MaterialApp(home: LocalDulaLobbyScreen.join()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('NEARBY ROOMS'), findsOneWidget);
    expect(find.text('CONNECT MANUALLY'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('M1 performs a real loopback handshake and two-player ready gate', () async {
    final host = LocalDulaLanSession();
    final joining = LocalDulaLanSession();
    addTearDown(() async {
      await joining.close();
      await host.close();
    });

    await host.startHosting(
      player: hostPlayer,
      fixedRoomCode: 'MAYA24',
      enableDiscovery: false,
    );
    expect(host.hostPort, isNotNull);

    await joining.joinHost(
      player: joiningPlayer,
      address: InternetAddress.loopbackIPv4.address,
      port: host.hostPort!,
      code: 'MAYA24',
    );
    await _waitFor(() => host.isConnected && joining.isConnected,'Court-reset connection');

    expect(host.peerPlayer?.name, 'DIEGO');
    expect(joining.peerPlayer?.name, 'MAYA');
    expect(host.trayCompatible, isTrue);
    expect(joining.trayCompatible, isTrue);

    host.proposeCourt('siquijor_court_01');
    await _waitFor(() => joining.selectedCourt == 'siquijor_court_01');
    expect(joining.localCourtConfirmed, isFalse);

    joining.confirmCourt();
    await _waitFor(() => host.peerCourtConfirmed);
    expect(host.courtAgreement, isTrue);
    expect(joining.courtAgreement, isTrue);

    host.setReady(true);
    joining.setReady(true);
    await _waitFor(() => host.canBegin && joining.canBegin);
  });

  test('M1 resets both ready states whenever the host changes Court', () async {
    final host = LocalDulaLanSession();
    final joining = LocalDulaLanSession();
    addTearDown(() async {
      await joining.close();
      await host.close();
    });

    await host.startHosting(
      player: hostPlayer,
      fixedRoomCode: 'COURT1',
      enableDiscovery: false,
    );
    await joining.joinHost(
      player: joiningPlayer,
      address: InternetAddress.loopbackIPv4.address,
      port: host.hostPort!,
      code: 'COURT1',
    );
    await _waitFor(() => host.isConnected && joining.isConnected);
    host.proposeCourt('siquijor_court_01');
    await _waitFor(() => joining.selectedCourt != null,'initial Court proposal');
    joining.confirmCourt();
    await _waitFor(() => host.peerCourtConfirmed,'initial Court confirmation');
    host.setReady(true);
    joining.setReady(true);
    await _waitFor(() => host.canBegin && joining.canBegin,'initial Ready agreement');

    host.proposeCourt('davao_court_02');
    await _waitFor(() => joining.selectedCourt == 'davao_court_02','replacement Court proposal');
    expect(host.localReady, isFalse);
    expect(host.peerReady, isFalse);
    expect(joining.localReady, isFalse);
    expect(joining.peerReady, isFalse);
    expect(host.canBegin, isFalse);
    expect(joining.canBegin, isFalse);
  });

  test('M1 rejects a wrong room code without closing the host room', () async {
    final host = LocalDulaLanSession();
    final joining = LocalDulaLanSession();
    addTearDown(() async {
      await joining.close();
      await host.close();
    });

    await host.startHosting(
      player: hostPlayer,
      fixedRoomCode: 'RIGHT1',
      enableDiscovery: false,
    );
    await joining.joinHost(
      player: joiningPlayer,
      address: InternetAddress.loopbackIPv4.address,
      port: host.hostPort!,
      code: 'WRONG1',
    );
    await _waitFor(() => joining.phase == LocalDulaPhase.error);
    expect(joining.errorMessage, contains('room code'));
    await _waitFor(() => host.phase == LocalDulaPhase.hosting);
    expect(host.hostPort, isNotNull);
  });

  test('M1 routes Local Dula to LAN lobby and declares platform access', () {
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();
    final transport = File(
      'lib/features/dula/local/local_dula_lan_session.dart',
    ).readAsStringSync();
    final android = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final ios = File('ios/Runner/Info.plist').readAsStringSync();

    expect(approved, contains('LocalDulaLobbyScreen.host'));
    expect(approved, contains('LocalDulaLobbyScreen.join'));
    expect(approved, contains('HexEngagementRules.courtId'));
    expect(approved, isNot(contains('SEARCHING FOR LOCAL HOSTS')));
    expect(lobby, contains('NEARBY ROOMS'));
    expect(lobby, contains('CONNECT MANUALLY'));
    expect(lobby, contains('LAN LOBBY VERIFIED · COURT SYNC M2'));
    expect(transport, contains('RawDatagramSocket.bind'));
    expect(transport, contains('ServerSocket.bind'));
    expect(transport, contains('.cast<List<int>>()'));
    expect(transport, contains('.transform(utf8.decoder)'));
    expect(transport, contains('protocolVersion = 1'));
    expect(android, contains('android.permission.INTERNET'));
    expect(android, contains('android.permission.CHANGE_WIFI_MULTICAST_STATE'));
    expect(ios, contains('NSLocalNetworkUsageDescription'));
  });
}
