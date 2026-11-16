import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('M4.4C Court16 Mountain Lake drives Sirena Water Travel', () {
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

    expect(
      legal.any((hex) => HexEngagementRules.distance(origin, hex) > 1),
      isTrue,
    );
  });

  test('M4.4C newly summoned Sirena remains Move 1', () {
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

  test('M4.4C routing imports remain syntactically valid', () {
    final ai = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();
    final local = File(
      'lib/features/dula/local/local_dula_basic_action_reducer.dart',
    ).readAsStringSync();
    final presentation = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(ai, isNot(contains('iimport ')));
    expect(ai, isNot(contains('\nmport ')));
    expect(local, isNot(contains('iimport ')));
    expect(local, isNot(contains('\nmport ')));

    expect(
      ai,
      contains("import '../domain/court_exact_hex_terrain_resolver.dart';"),
    );
    expect(
      local,
      contains("import '../domain/court_exact_hex_terrain_resolver.dart';"),
    );

    expect(
      ai,
      contains('CourtExactHexTerrainResolver.legalMovementHexes('),
    );
    expect(
      local,
      contains('CourtExactHexTerrainResolver.legalMovementHexes('),
    );
    expect(
      presentation,
      contains('CourtExactHexTerrainResolver.legalMovementHexes('),
    );
  });

  test('M4.4C preserves Court15 terrain authority', () {
    final court15 = BibayCourtManifest.siquijorHexCourt15;
    for (var hex = 0; hex < HexEngagementRules.hexCount; hex++) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court15,
          globalHex: hex,
        ),
        HexEngagementRules.terrainAt(hex).affinities,
      );
    }
  });
}
