import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  final courts = [
    BibayCourtManifest.siquijorHexCourt15,
    BibayCourtManifest.davaoRegionCourt16,
    BibayCourtManifest.biringanHexCourt17,
  ];

  test('M8.1 Court15 Court16 Court17 are the validated exact-hex Dula references', () {
    expect(
      courts.map((court) => court.id).toList(),
      [
        'siquijor_hex_15',
        'court_16_davao_region',
        'court_17_biringan',
      ],
    );

    for (final court in courts) {
      expect(court.usesHexEngagement, isTrue, reason: court.id);
      expect(court.availableInDula, isTrue, reason: court.id);
      expect(court.playableHexCount, 30, reason: court.id);
      expect(court.zones.length, 5, reason: court.id);
      expect(
        BibayCourtManifest.validationIssues(court),
        isEmpty,
        reason: court.id,
      );
    }
  });

  test('M8.1 all three approved exact-hex Court backgrounds exist and are distinct', () {
    final assets = courts.map((court) => court.mapAsset).toList();

    expect(assets.every((asset) => asset != null && asset.isNotEmpty), isTrue);
    expect(assets.toSet().length, 3);

    for (final asset in assets.whereType<String>()) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  test('M8.1 preserves the legacy productionReferenceCourts registry boundary', () {
    final legacyIds = BibayCourtManifest.productionReferenceCourts
        .map((court) => court.id)
        .toSet();

    expect(legacyIds, isNot(contains('siquijor_hex_15')));
    expect(legacyIds, isNot(contains('court_16_davao_region')));
    expect(legacyIds, isNot(contains('court_17_biringan')));
    expect(legacyIds, contains('siquijor_01'));
    expect(legacyIds, contains('davao_02'));
    expect(legacyIds, contains('biringan_03'));
  });

  test('M8.1 Dula vs AI exposes all three exact-hex reference Courts', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("'SIQUIJOR'=>BibayCourtManifest.siquijorHexCourt15.id"),
    );
    expect(
      source,
      contains("'DAVAO'=>BibayCourtManifest.davaoRegionCourt16.id"),
    );
    expect(
      source,
      contains("'BIRINGAN'=>BibayCourtManifest.biringanHexCourt17.id"),
    );
    expect(
      source,
      contains(
        'Court 15, Court 16, and Court 17 share the same exact-hex gameplay foundation.',
      ),
    );
  });

  test('M8.1 Local Dula selector exposes the same three exact-hex Court IDs', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(source, contains("id: 'siquijor_hex_15'"));
    expect(source, contains("id: 'court_16_davao_region'"));
    expect(source, contains("id: 'court_17_biringan'"));
    expect(source, contains('session.proposeCourt(courtId)'));
  });

  test('M8.1 Court17 retains its later release-readiness and story gate', () {
    final court = BibayCourtManifest.biringanHexCourt17;

    expect(court.productionReady, isTrue);
    expect(court.developmentOnly, isFalse);
    expect(court.hiddenLocation, isTrue);
    expect(court.initiallyUnlocked, isFalse);
    expect(court.availableInSuroy, isFalse);
    expect(court.entryRequirementIds, contains('story.biringan.invitation'));
  });
}
