import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('M4.4B Court16 Mountain Lake drives live Sirena legal movement', () {
    final court = BibayCourtManifest.davaoRegionCourt16;
    final water = CourtExactHexTerrainResolver.waterHexesFor(court);
    expect(water, hasLength(6));

    final origin = water.firstWhere(
      (hex) => HexEngagementRules.adjacentHexes(hex).any(water.contains),
    );

    expect(
      CourtExactHexTerrainResolver.baseAffinitiesAt(
        court: court,
        globalHex: origin,
      ),
      contains(AffinityType.water),
    );

    final legal = CourtExactHexTerrainResolver.legalMovementHexes(
      court: court,
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: false,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
    );

    expect(legal.where(water.contains), isNotEmpty);
    expect(
      legal.any((hex) => HexEngagementRules.distance(origin, hex) > 1),
      isTrue,
      reason: 'Court16 lake should expose extended Water Travel destinations.',
    );
  });

  test('M4.4B newly summoned Sirena remains Move 1', () {
    final court = BibayCourtManifest.davaoRegionCourt16;
    final origin = Court16DavaoHexMatrix.hexes
        .firstWhere((hex) => hex.primaryAffinity == AffinityType.water)
        .globalHex;

    final legal = CourtExactHexTerrainResolver.legalMovementHexes(
      court: court,
      beingId: 'sirena',
      origin: origin,
      baseMove: 1,
      newlySummoned: true,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
    );

    expect(
      legal.every((hex) => HexEngagementRules.distance(origin, hex) <= 1),
      isTrue,
    );
  });

  test('M4.4B live presentation AI and Local Dula use Court-aware legal movement', () {
    final presentation = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final ai = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();
    final local = File(
      'lib/features/dula/local/local_dula_basic_action_reducer.dart',
    ).readAsStringSync();

    for (final source in <String>[presentation, ai, local]) {
      expect(
        source,
        contains('CourtExactHexTerrainResolver.legalMovementHexes('),
      );
    }

    expect(
      presentation,
      isNot(contains(':HexEngagementRules.legalMovementHexes(')),
    );
  });

  test('M4.4B Court15 affinity authority remains unchanged', () {
    final court = BibayCourtManifest.siquijorHexCourt15;
    for (var hex = 0; hex < HexEngagementRules.hexCount; hex++) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: hex,
        ),
        HexEngagementRules.terrainAt(hex).affinities,
      );
    }
  });
}
