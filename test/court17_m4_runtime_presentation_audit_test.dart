import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court17_biringan_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';

void main() {
  test('Court17 M4/M5 runtime is exact-hex with approved map asset installed', () {
    final court = CourtRegistry.biringanHexCourt17;

    expect(court.id, Court17BiringanHexMatrix.courtId);
    expect(court.usesHexEngagement, isTrue);
    expect(court.mapAsset, 'assets/courts/biringan_court_17.png');
    expect(court.visualProfileId, 'biringan_visual_v1');
  });

  test('Court17 runtime presentation remains CourtDefinition-driven', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_courtDefinition.usesHexEngagement'));
    expect(source, contains('_courtDefinition.mapAsset'));
    expect(source, contains('CourtExactHexTerrainResolver.baseAffinitiesAt('));
  });

  test('Court17 exact-hex affinity authority remains live after background install', () {
    final court = CourtRegistry.biringanHexCourt17;

    for (final profile in Court17BiringanHexMatrix.hexes) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: profile.globalHex,
        ),
        Court17BiringanHexMatrix.affinitiesAtGlobalHex(profile.globalHex),
        reason: 'hex ${profile.globalHex}',
      );
    }
  });

  test('Court17 approved background is now part of the runtime contract', () {
    final court = CourtRegistry.biringanHexCourt17;
    final presentation = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court.mapAsset, 'assets/courts/biringan_court_17.png');
    expect(
      presentation,
      contains('final mapAsset=_courtDefinition.mapAsset'),
    );
    expect(presentation, contains('mapAsset!=null'));
  });

  test('Court17 selector exposure is active in Dula vs AI after M7A', () {
    final screens=File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    expect(
      screens,
      contains("'BIRINGAN'=>BibayCourtManifest.biringanHexCourt17.id"),
    );
  });

}
