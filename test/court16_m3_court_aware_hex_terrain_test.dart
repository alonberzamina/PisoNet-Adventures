import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('Court 16 M3 routes Davao affinities from its scattered matrix', () {
    final court = BibayCourtManifest.davaoRegionCourt16;

    for (final hex in Court16DavaoHexMatrix.hexes) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: hex.globalHex,
        ),
        Court16DavaoHexMatrix.affinitiesAtGlobalHex(hex.globalHex),
      );
    }
  });

  test('Court 16 M3 preserves Court 15 immutable affinity map', () {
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

  test('Court 16 M3 DulaMatchController uses Davao affinity authority', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.davaoRegionCourt16,
    );

    final forestHex = Court16DavaoHexMatrix.hexes
        .firstWhere((hex) => hex.primaryAffinity == AffinityType.forest)
        .globalHex;
    final lakeHex = Court16DavaoHexMatrix.hexes
        .firstWhere((hex) => hex.primaryAffinity == AffinityType.water)
        .globalHex;

    expect(match.affinitiesAtHex(forestHex), contains(AffinityType.forest));
    expect(match.affinitiesAtHex(forestHex), isNot(contains(AffinityType.water)));
    expect(match.affinitiesAtHex(lakeHex), contains(AffinityType.water));
  });

  test('Court 16 M3 Sirena recognizes Davao Mountain Lake instead of Court 15 terrain', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.davaoRegionCourt16,
    )..round = 2;

    final lakeHex = Court16DavaoHexMatrix.hexes
        .firstWhere((hex) => hex.primaryAffinity == AffinityType.water)
        .globalHex;
    final sirenaBeing = prototypeBeings.firstWhere((being) => being.id == 'sirena');
    final sirena = BattleBeingInstance(
      instanceId: 'court16-sirena',
      ownerId: 'player_a',
      being: sirenaBeing,
      zoneIndex: lakeHex ~/ 6,
      hp: 85,
      maxHp: 85,
    );

    match.activeBeings.add(sirena);
    match.setBeingExactHex(sirena.instanceId, lakeHex);

    expect(match.isSirenaWaterTravelActive(sirena), isTrue);
  });

  test('Court 16 M3 connected water traversal follows Davao Lake hexes', () {
    final court = BibayCourtManifest.davaoRegionCourt16;
    final water = CourtExactHexTerrainResolver.waterHexesFor(court);
    expect(water, hasLength(6));

    final connectedOrigin = water.firstWhere(
      (hex) => HexEngagementRules.adjacentHexes(hex).any(water.contains),
    );
    final reachable = CourtExactHexTerrainResolver.reachableWaterHexes(
      court: court,
      origin: connectedOrigin,
      move: 3,
      occupiedHexes: const <int>{},
    );

    expect(reachable, isNotEmpty);
    expect(reachable.every(water.contains), isTrue);
  });
}
