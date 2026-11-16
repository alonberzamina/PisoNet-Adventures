import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Court17 M7E marks validated Biringan Court production-ready for Dula', () {
    final court = BibayCourtManifest.biringanHexCourt17;
    expect(court.productionReady, isTrue);
    expect(court.developmentOnly, isFalse);
    expect(court.availableInDula, isTrue);
    expect(court.availableInSuroy, isFalse);
    expect(court.hiddenLocation, isTrue);
    expect(court.initiallyUnlocked, isFalse);
  });

  test('Court17 M7E keeps Biringan story gate metadata intact', () {
    final court = BibayCourtManifest.biringanHexCourt17;
    expect(court.entryRequirementIds, contains('story.biringan.invitation'));
    expect(court.mapAsset, 'assets/courts/biringan_court_17.png');
    expect(court.usesHexEngagement, isTrue);
  });

  test('Court17 M7E AI setup copy recognizes all three exact-hex Courts', () {
    final screens = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      screens,
      contains(
        'Court 15, Court 16, and Court 17 share the same exact-hex gameplay foundation.',
      ),
    );
    expect(
      screens,
      isNot(contains(
        'Court 15 and Court 16 share the same exact-hex gameplay foundation.',
      )),
    );
  });
}
