import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_rules.dart';

void main() {
  test('M2.21.7.5 R1 host rules own FULL12 tray format', () async {
    final session = LocalDulaLanSession();
    addTearDown(session.close);

    const tray = <String, int>{
      'being:aswang': 2,
      'being:duwende': 2,
      'being:tiyanak': 2,
      'being:kapre': 2,
      'being:sirena': 2,
      'being:tikbalang': 2,
    };

    final staleManifest = LocalDulaPlayerManifest(
      name: 'MAYA',
      trayCount: 12,
      trayFingerprint: LocalDulaLanSession.fingerprintTray(tray),
      summoningDevice: 'bisig',
      trayFormat: LocalDulaTrayFormat.quick5,
      tray: tray,
      trayValid: true,
    );

    final rules = LocalDulaMatchRules.defaults.copyWith(
      battleTrayCoinLimit: 12,
    );

    await session.startHosting(
      player: staleManifest,
      matchRules: rules,
      courtId: 'siquijor_hex_15',
      fixedRoomCode: 'R17512',
      enableDiscovery: false,
    );

    expect(session.selectedMatchRules.battleTrayCoinLimit, 12);
    expect(session.selectedTrayFormat, LocalDulaTrayFormat.full12);
    expect(session.localPlayer!.trayFormat, LocalDulaTrayFormat.full12);
  });

  test('M2.21.7.5 R1 host rules own STANDARD8 tray format', () async {
    final session = LocalDulaLanSession();
    addTearDown(session.close);

    const tray = <String, int>{
      'being:aswang': 2,
      'being:duwende': 2,
      'being:tiyanak': 2,
      'being:kapre': 2,
    };

    final staleManifest = LocalDulaPlayerManifest(
      name: 'MAYA',
      trayCount: 8,
      trayFingerprint: LocalDulaLanSession.fingerprintTray(tray),
      summoningDevice: 'bisig',
      trayFormat: LocalDulaTrayFormat.quick5,
      tray: tray,
      trayValid: true,
    );

    final rules = LocalDulaMatchRules.defaults.copyWith(
      battleTrayCoinLimit: 8,
    );

    await session.startHosting(
      player: staleManifest,
      matchRules: rules,
      courtId: 'siquijor_hex_15',
      fixedRoomCode: 'R17508',
      enableDiscovery: false,
    );

    expect(session.selectedTrayFormat, LocalDulaTrayFormat.standard8);
    expect(session.localPlayer!.trayFormat, LocalDulaTrayFormat.standard8);
  });
}
