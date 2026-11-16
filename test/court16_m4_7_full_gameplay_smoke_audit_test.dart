import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  final court16 = BibayCourtManifest.davaoRegionCourt16;
  final court15 = BibayCourtManifest.siquijorHexCourt15;

  test('M4.7 Court16 registration and Court15 foundation remain intact', () {
    expect(court16.id, Court16DavaoHexMatrix.courtId);
    expect(court16.usesHexEngagement, isTrue);
    expect(court16.playableHexCount, 30);
    expect(court16.developmentOnly, isTrue);

    expect(court15.usesHexEngagement, isTrue);
    expect(court15.playableHexCount, 30);
  });

  test('M4.7 Court16 exposes all 30 exact hexes with valid Court15 geometry', () {
    expect(Court16DavaoHexMatrix.hexes, hasLength(30));

    final seen = <int>{};
    for (final profile in Court16DavaoHexMatrix.hexes) {
      expect(HexEngagementRules.isValidHex(profile.globalHex), isTrue);
      seen.add(profile.globalHex);

      final coords = HexEngagementRules.coordinates(profile.globalHex);
      expect(coords.$1, inInclusiveRange(0, 2));
      expect(coords.$2, inInclusiveRange(0, 9));
    }
    expect(seen, hasLength(30));
  });

  test('M4.7 Court16 approved affinity coverage is complete', () {
    final counts = <AffinityType, int>{};
    for (var hex = 0; hex < HexEngagementRules.hexCount; hex++) {
      final affinities = CourtExactHexTerrainResolver.baseAffinitiesAt(
        court: court16,
        globalHex: hex,
      );
      expect(affinities, isNotEmpty, reason: 'Court16 hex $hex has no affinity.');
      for (final affinity in affinities) {
        counts[affinity] = (counts[affinity] ?? 0) + 1;
      }
    }

    expect(counts[AffinityType.forest], greaterThan(0));
    expect(counts[AffinityType.village], greaterThan(0));
    expect(counts[AffinityType.water], greaterThan(0));
    expect(counts[AffinityType.clearing], greaterThan(0));
  });

  test('M4.7 Court15 terrain authority is unchanged', () {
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

  test('M4.7 Sirena Water Travel still resolves from Court16 water hexes', () {
    final water = CourtExactHexTerrainResolver.waterHexesFor(court16);
    expect(water, isNotEmpty);

    final origin = water.firstWhere(
      (hex) => HexEngagementRules.adjacentHexes(hex).any(water.contains),
    );

    expect(
      CourtExactHexTerrainResolver.sirenaWaterTravelIsActive(
        court: court16,
        beingId: 'sirena',
        origin: origin,
      ),
      isTrue,
    );

    final reachable = CourtExactHexTerrainResolver.reachableWaterHexes(
      court: court16,
      origin: origin,
      move: 3,
      occupiedHexes: const <int>{},
    );
    expect(reachable, isNotEmpty);
  });

  test('M4.7 live gameplay routes remain Court-aware', () {
    final presentation = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();
    final ai = File(
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
    ).readAsStringSync();
    final baguhanAi = File(
      'lib/features/dula/ai/baguhan_dula_ai_controller.dart',
    ).readAsStringSync();
    final local = File(
      'lib/features/dula/local/local_dula_basic_action_reducer.dart',
    ).readAsStringSync();

    expect(
      presentation,
      contains('CourtExactHexTerrainResolver.legalMovementHexes('),
    );
    expect(
      presentation,
      contains('CourtExactHexTerrainResolver.baseAffinitiesAt('),
    );

    expect(
      controller,
      contains('CourtExactHexTerrainResolver.movementAllowance('),
    );
    expect(
      controller,
      contains('CourtExactHexTerrainResolver.reachableWaterHexes('),
    );
    expect(controller, contains('affinitiesForBeingPosition('));

    expect(
      ai,
      contains('CourtExactHexTerrainResolver.legalMovementHexes('),
    );
    expect(
      local,
      contains('CourtExactHexTerrainResolver.legalMovementHexes('),
    );

    expect(
      baguhanAi,
      contains('Court16DavaoHexMatrix.affinitiesAtGlobalHex(globalHex)'),
    );
  });

  test('M4.7 Court16 keeps exact-hex summon, attack, trap, and defeat contracts', () {
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    for (final marker in <String>[
      'setBeingExactHex(',
      'exactHexByBeingInstance',
      'releaseDefeatedBeingHexes()',
      'canAttack(',
      'deployedTraps',
      'temporaryWaterHexes',
      'beingHasZoneAffinity(',
    ]) {
      expect(controller, contains(marker), reason: marker);
    }
  });

  test('M4.7 Court16 approved background remains wired and unchanged by audit', () {
    // Court16's definition lives in CourtRegistry/court_definition.dart.
    // BibayCourtManifest is only a facade, so verify the resolved runtime object
    // instead of searching the facade source for registry literals.
    expect(court16.id, 'court_16_davao_region');
    expect(court16.visualProfileId, 'davao_visual_v1');
    expect(court16.mapAsset, 'assets/courts/davao_region_court_16.png');
  });

  test('M4.7 no stale Court15-only legal movement route remains in live paths', () {
    final files = <String>[
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
      'lib/features/dula/ai/dula_legal_action_enumerator.dart',
      'lib/features/dula/local/local_dula_basic_action_reducer.dart',
    ];

    for (final path in files) {
      final source = File(path).readAsStringSync();
      expect(
        source,
        isNot(contains('HexEngagementRules.legalMovementHexes(')),
        reason: path,
      );
    }
  });
}
