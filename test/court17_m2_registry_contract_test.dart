import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Court17 M2/M5/M7E exact-hex Biringan registry contract is stable', () {
    final court = CourtRegistry.biringanHexCourt17;
    expect(court.id, 'court_17_biringan');
    expect(court.name, 'Court 17');
    expect(court.location, 'Biringan');
    expect(court.availableInDula, isTrue);
    expect(court.availableInSuroy, isFalse);
    expect(court.initiallyUnlocked, isFalse);
    expect(court.hiddenLocation, isTrue);
    expect(court.entryRequirementIds, contains('story.biringan.invitation'));
    expect(court.productionReady, isTrue);
    expect(court.developmentOnly, isFalse);
    expect(court.usesHexEngagement, isTrue);
    expect(court.mapAsset, 'assets/courts/biringan_court_17.png');
  });

  test('Court17 preserves five approved six-hex Biringan identities', () {
    final court = CourtRegistry.biringanHexCourt17;
    expect(court.zones, hasLength(5));

    final labels = court.zones.map((zone) => zone.environmentLabel).toList();
    expect(labels, <String?>[
      'ANCIENT BALETE FOREST',
      'VANISHING ROAD',
      'HIDDEN CITY',
      'MIRROR RIVER',
      'VANISHING CEMETERY',
    ]);

    expect(court.zones.every((zone) => zone.playableHexCount == 6), isTrue);

    expect(
      court.zones[0].effectiveAffinities,
      <AffinityType>{AffinityType.forest},
    );
    expect(
      court.zones[1].effectiveAffinities,
      <AffinityType>{AffinityType.village},
    );
    expect(
      court.zones[2].effectiveAffinities,
      <AffinityType>{AffinityType.clearing},
    );
    expect(
      court.zones[3].effectiveAffinities,
      <AffinityType>{AffinityType.water},
    );
    expect(
      court.zones[4].effectiveAffinities,
      <AffinityType>{AffinityType.enchanted},
    );
  });

  test('Court17 remains development-registry only and resolves by stable id', () {
    expect(
      CourtRegistry.devCourts.map((court) => court.id),
      contains('court_17_biringan'),
    );
    expect(
      CourtRegistry.courts.map((court) => court.id),
      isNot(contains('court_17_biringan')),
    );

    expect(
      CourtRegistry.byId('court_17_biringan').id,
      'court_17_biringan',
    );

    expect(
      BibayCourtManifest.biringanHexCourt17.id,
      'court_17_biringan',
    );
    expect(
      BibayCourtManifest.devDulaCourts.map((court) => court.id),
      contains('court_17_biringan'),
    );
  });

  test('Court17 does not replace legacy Biringan Court03', () {
    expect(CourtRegistry.biringanCourt03.id, 'biringan_03');
    expect(CourtRegistry.biringanCourt03.productionReady, isTrue);
    expect(CourtRegistry.biringanHexCourt17.id, isNot('biringan_03'));
  });

  test('Court17 has no Coast and no Hidden Palace identity', () {
    final court = CourtRegistry.biringanHexCourt17;

    expect(
      court.zones.any(
        (zone) => zone.effectiveAffinities.contains(AffinityType.coast),
      ),
      isFalse,
    );
    expect(
      court.zones.map((zone) => zone.environmentLabel),
      isNot(contains('HIDDEN PALACE')),
    );
  });
}
