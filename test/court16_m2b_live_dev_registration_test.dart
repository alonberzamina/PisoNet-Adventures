import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Court 16 M2B registers new Davao Region as a distinct exact-hex Court', () {
    final court = BibayCourtManifest.davaoRegionCourt16;

    expect(court.id, Court16DavaoHexMatrix.courtId);
    expect(court.name, 'Court 16');
    expect(court.location, 'Davao Region');
    expect(court.region, 'Davao Region');
    expect(court.category, CourtCategory.realWorld);
    expect(court.usesHexEngagement, isTrue);
    expect(court.developmentOnly, isTrue);
    expect(court.productionReady, isFalse);
    expect(court.zones, hasLength(5));
    expect(court.playableHexCount, 30);
  });

  test('Court 16 M2B keeps approved five Davao identities in canonical order', () {
    final zones = BibayCourtManifest.davaoRegionCourt16.zones;

    expect(zones.map((z) => z.position), CourtZonePosition.values);
    expect(
      zones.map((z) => z.environmentLabel).toList(),
      <String?>[
        'LOWLAND FOREST',
        'FOOTHILL VILLAGE',
        'MOUNTAIN LAKE',
        'VOLCANIC CLEARING',
        'HIGH FOREST',
      ],
    );
    expect(
      zones.map((z) => z.affinity).toList(),
      <CourtAffinity>[
        CourtAffinity.forest,
        CourtAffinity.village,
        CourtAffinity.water,
        CourtAffinity.clearing,
        CourtAffinity.forest,
      ],
    );
  });

  test('Court 16 M2B resolves through byId and appears only in Dev Dula', () {
    final resolved = BibayCourtManifest.byId(Court16DavaoHexMatrix.courtId);
    expect(identical(resolved, BibayCourtManifest.davaoRegionCourt16), isTrue);

    expect(
      BibayCourtManifest.devDulaCourts.map((court) => court.id),
      contains(Court16DavaoHexMatrix.courtId),
    );
    expect(
      BibayCourtManifest.dulaCourts.map((court) => court.id),
      isNot(contains(Court16DavaoHexMatrix.courtId)),
    );
  });

  test('Court 16 M2B preserves Court 15 and legacy Davao identities', () {
    expect(BibayCourtManifest.siquijorHexCourt15.id, 'siquijor_hex_15');
    expect(BibayCourtManifest.siquijorHexCourt15.usesHexEngagement, isTrue);

    expect(BibayCourtManifest.davaoCourt02.id, 'davao_02');
    expect(BibayCourtManifest.davaoCourt02.productionReady, isTrue);
    expect(
      BibayCourtManifest.davaoCourt02.id,
      isNot(BibayCourtManifest.davaoRegionCourt16.id),
    );
  });

  test('Court 16 M2B keeps the M1 scattered matrix separate from zone metadata', () {
    expect(Court16DavaoHexMatrix.hexes, hasLength(30));
    for (final biome in Court16DavaoBiome.values) {
      expect(Court16DavaoHexMatrix.hexesForBiome(biome), hasLength(6));
    }

    // Registration does not pretend five six-hex zones are the scattered
    // per-hex affinity authority. M3 will wire this matrix to runtime/rendering.
    expect(BibayCourtManifest.davaoRegionCourt16.zones, hasLength(5));
  });
}
