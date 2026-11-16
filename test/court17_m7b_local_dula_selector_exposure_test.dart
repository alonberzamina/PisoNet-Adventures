import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final local = File(
    'lib/features/dula/local/local_dula_lobby_screen.dart',
  ).readAsStringSync();
  final services = File(
    'lib/features/dula/domain/pisonet_court_services.dart',
  ).readAsStringSync();

  test('Court17 M7B exposes Court15 Court16 Court17 in Local Dula selector', () {
    final start = local.indexOf(
      'class _LocalDulaCourtSelectionScreenState',
    );
    final end = local.indexOf(
      'class LocalDulaLobbyScreen',
      start,
    );
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final block = local.substring(start, end);
    expect(block, contains("id: 'siquijor_hex_15'"));
    expect(block, contains("id: 'court_16_davao_region'"));
    expect(block, contains("id: 'court_17_biringan'"));
    expect(block, contains("artwork: 'assets/courts/biringan_court_17.png'"));
    expect(block, contains("location: 'BIRINGAN'"));
    expect(block, contains("name: 'COURT 17'"));
  });

  test('Court17 M7B keeps existing Local Dula proposeCourt synchronization', () {
    expect(local, contains('session.proposeCourt(courtId)'));
    expect(local, contains('initialCourtId:_hostCourtId ?? session.selectedCourt'));
  });

  test('Court17 M7B uses three-column landscape selector without touching LAN transport', () {
    final start = local.indexOf(
      'class _LocalDulaCourtSelectionScreenState',
    );
    final end = local.indexOf(
      'class LocalDulaLobbyScreen',
      start,
    );
    final block = local.substring(start, end);
    expect(block, contains('crossAxisCount: spec.isLandscape ? 3 : 1'));
  });

  test('Court17 M7B retains canonical Court17 facade', () {
    expect(
      RegExp(
        r'static\s+const\s+biringanHexCourt17\s*=\s*CourtRegistry\.biringanHexCourt17\s*;',
      ).hasMatch(services),
      isTrue,
    );
  });
}
