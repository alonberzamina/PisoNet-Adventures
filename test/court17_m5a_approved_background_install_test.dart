import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main() {
  test('Court17 M5A/M7E approved background is wired to production-ready Court17 only', () {
    final court = CourtRegistry.biringanHexCourt17;
    expect(court.mapAsset, 'assets/courts/biringan_court_17.png');
    expect(court.productionReady, isTrue);
    expect(court.developmentOnly, isFalse);
    expect(court.availableInDula, isTrue);
    expect(court.availableInSuroy, isFalse);

    final siquijor = CourtRegistry.siquijorHexCourt15;
    final davao = CourtRegistry.davaoRegionCourt16;
    expect(siquijor.mapAsset, isNot(court.mapAsset));
    expect(davao.mapAsset, isNot(court.mapAsset));
  });

  test('Court17 M5A approved background asset exists and is substantial', () {
    final file = File('assets/courts/biringan_court_17.png');

    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), 3339364);
  });

  test('Court17 M5A approved background remains installed after later AI selector exposure', () {
    final screens=File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    expect(
      screens,
      contains("'BIRINGAN'=>BibayCourtManifest.biringanHexCourt17.id"),
    );
  });

}
