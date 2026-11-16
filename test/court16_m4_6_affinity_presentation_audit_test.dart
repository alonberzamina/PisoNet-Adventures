import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  final court = BibayCourtManifest.davaoRegionCourt16;

  test('M4.6 every current Being uses Court16 exact-hex affinity authority', () {
    for (final being in prototypeBeings) {
      final match = DulaMatchController(courtDefinition: court);

      for (final hex in Court16DavaoHexMatrix.hexes) {
        final instance = BattleBeingInstance(
          instanceId: 'm4-6-${being.id}-${hex.globalHex}',
          ownerId: 'player_a',
          being: being,
          zoneIndex: hex.globalHex ~/ 6,
          hp: 1,
          maxHp: 1,
        );

        match.activeBeings
          ..clear()
          ..add(instance);
        match.setBeingExactHex(instance.instanceId, hex.globalHex);

        final affinities = CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: hex.globalHex,
        );
        final expected = DudayAffinityResolver.matchesAffinities(
          being: being,
          affinities: affinities,
        );

        expect(
          match.beingHasZoneAffinity(instance),
          expected,
          reason:
              '${being.id} must recognize Court16 display hex '
              '${hex.globalHex} through the same exact-hex affinity set.',
        );
      }
    }
  });

  test('M4.6 approved mixed-affinity hexes remain visible to the shared resolver', () {
    final expectedByDisplay = <int, Set<String>>{
      4: {'village', 'forest'},
      15: {'water', 'village'},
      18: {'clearing', 'forest'},
      27: {'clearing'},
    };

    for (final entry in expectedByDisplay.entries) {
      final profile = Court16DavaoHexMatrix.hexes.firstWhere(
        (hex) =>
            // Use the matrix's established Court15 display-number mapping.
            // Avoid duplicating geometry in this audit.
            Court16DavaoHexMatrix.affinitiesAtGlobalHex(hex.globalHex)
                    .map((affinity) => affinity.name)
                    .toSet()
                    .containsAll(entry.value) &&
                Court16DavaoHexMatrix.affinitiesAtGlobalHex(hex.globalHex)
                        .length ==
                    entry.value.length,
      );
      final actual = CourtExactHexTerrainResolver.baseAffinitiesAt(
        court: court,
        globalHex: profile.globalHex,
      ).map((affinity) => affinity.name).toSet();
      expect(actual, entry.value);
    }
  });

  test('M4.6 presentation affinity aura uses Court-aware exact-hex terrain', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    final anchor = source.indexOf('final positionAffinities=usesHexEngagement');
    expect(anchor, greaterThanOrEqualTo(0));

    final end = (anchor + 900).clamp(0, source.length);
    final window = source.substring(anchor, end);

    expect(
      window,
      contains('CourtExactHexTerrainResolver.baseAffinitiesAt('),
    );
    expect(window, contains('court:courtDefinition'));
    expect(window, contains('globalHex:global'));
    expect(window, contains('DudayAffinityResolver.matchesAffinities('));
    expect(
      window,
      isNot(contains('HexEngagementRules.terrainAt(global).affinities')),
    );
  });

  test('M4.6 affinity aura and healing feedback remain wired to gameplay state', () {
    final presentation = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(presentation, contains('showAffinityAura'));
    expect(presentation, contains('showHealingBurst'));
    expect(presentation, contains('lastZoneAffinityHeals'));
    expect(controller, contains('affinitiesForBeingPosition('));
    expect(controller, contains('beingHasZoneAffinity('));
    expect(controller, contains('AffinityHealingPolicy.potential('));
  });
}
