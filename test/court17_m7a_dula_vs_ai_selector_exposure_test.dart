import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final screens = File(
    'lib/features/home/presentation/approved_screens.dart',
  ).readAsStringSync();
  final services = File(
    'lib/features/dula/domain/pisonet_court_services.dart',
  ).readAsStringSync();
  final registry = File(
    'lib/features/dula/domain/court_definition.dart',
  ).readAsStringSync();
  final localLobby = File(
    'lib/features/dula/local/local_dula_lobby_screen.dart',
  ).readAsStringSync();

  test('Court17 M7A.2 facade exposes Court17', () {
    expect(
      RegExp(
        r'static\s+const\s+biringanHexCourt17\s*=\s*CourtRegistry\.biringanHexCourt17\s*;',
      ).hasMatch(services),
      isTrue,
    );
  });

  test('Court17 M7A.2 maps Biringan to Court17 in Dula vs AI', () {
    final start = screens.indexOf('Future<void> _selectAiCourt()');
    final end = screens.indexOf('Future<void> _beginAiDula()', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final block = screens.substring(start, end);
    expect(block, contains("'BIRINGAN'=>BibayCourtManifest.biringanHexCourt17.id"));
  });

  test('Court17 M7A.2 preserves registry metadata and AI-only exposure', () {
    expect(registry, contains("id:'court_17_biringan'"));
    expect(registry, contains("mapAsset:'assets/courts/biringan_court_17.png'"));
    expect(registry, contains('developmentOnly:true'));
    expect(localLobby, isNot(contains('BibayCourtManifest.biringanHexCourt17')));
  });
}
