import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court17_biringan_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

int _globalHexForDisplay(int display) {
  final row = (display - 1) ~/ 10;
  final column = (display - 1) % 10;
  final zone = column ~/ 2;
  final local = (2 - row) * 2 + (column % 2);
  return zone * 6 + local;
}

void main() {
  final court = BibayCourtManifest.biringanHexCourt17;

  test('Court17 M7D movement geometry remains the shared exact-hex authority', () {
    final origin = _globalHexForDisplay(15);
    final occupied = <int>{_globalHexForDisplay(16)};
    final enemies = <int>{_globalHexForDisplay(14)};

    final legal = HexEngagementRules.reachableHexes(
      origin: origin,
      move: 2,
      occupiedHexes: occupied,
      enemyHexes: enemies,
    );

    expect(legal.contains(origin), isFalse);
    expect(legal.intersection(occupied), isEmpty);
    expect(legal.every((hex) => HexEngagementRules.isValidHex(hex)), isTrue);
    expect(
      legal.every((hex) => HexEngagementRules.distance(origin, hex) <= 2),
      isTrue,
    );
  });

  test('Court17 M7D.1 Sirena Water Travel uses Court-aware Water-route authority', () {
    final origin = _globalHexForDisplay(17);

    expect(
      CourtExactHexTerrainResolver.movementAllowance(
        court: court,
        beingId: 'sirena',
        origin: origin,
        baseMove: 1,
        newlySummoned: false,
      ),
      3,
    );
    expect(
      CourtExactHexTerrainResolver.movementAllowance(
        court: court,
        beingId: 'sirena',
        origin: origin,
        baseMove: 1,
        newlySummoned: true,
      ),
      1,
    );

    final waterDestinations = CourtExactHexTerrainResolver.reachableWaterHexes(
      court: court,
      origin: origin,
      move: 3,
      occupiedHexes: const <int>{},
    );

    expect(waterDestinations, isNotEmpty);
    expect(
      waterDestinations.every(
        (hex) => CourtExactHexTerrainResolver.hasAffinity(
          court: court,
          globalHex: hex,
          affinity: AffinityType.water,
        ),
      ),
      isTrue,
      reason: 'Extended Sirena Water Travel must stay on Court17 Water-affinity hexes',
    );
    expect(
      waterDestinations.every(
        (hex) => HexEngagementRules.distance(origin, hex) <= 3,
      ),
      isTrue,
    );
  });
  test('Court17 M7D approved mixed affinities remain exact during gameplay lookup', () {
    const expected = <int, Set<AffinityType>>{
      13: {AffinityType.village, AffinityType.forest},
      14: {AffinityType.forest, AffinityType.water},
      15: {AffinityType.water, AffinityType.village},
      16: {AffinityType.water, AffinityType.clearing},
      18: {AffinityType.village, AffinityType.forest},
      25: {AffinityType.village, AffinityType.forest},
      26: {AffinityType.village, AffinityType.water},
      27: {AffinityType.village, AffinityType.water},
      28: {AffinityType.village, AffinityType.forest},
    };

    for (final entry in expected.entries) {
      final globalHex = _globalHexForDisplay(entry.key);
      expect(
        Court17BiringanHexMatrix.affinitiesAtGlobalHex(globalHex),
        entry.value,
        reason: 'visible hex ${entry.key}',
      );
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: globalHex,
        ),
        entry.value,
        reason: 'runtime visible hex ${entry.key}',
      );
    }
  });

  test('Court17 M7D Local Dula retains exact-hex trap trigger synchronization path', () {
    final reducer = File(
      'lib/features/dula/local/local_dula_basic_action_reducer.dart',
    ).readAsStringSync();

    expect(reducer, contains('exactHexEntryTriggersTrap'));
    expect(reducer, contains('destinationHex'));
    expect(reducer, contains('globalHex'));
  });

  test('Court17 M7D Local Dula retains synchronized rematch and preserved reconnect paths', () {
    final courtScreen = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(courtScreen, contains('requestRematch()'));
    expect(courtScreen, contains('respondToRematch(true)'));
    expect(
      courtScreen,
      contains('Accept another Dula using the same Court and Battle Trays?'),
    );

    expect(lobby, contains('requestPreservedMatchRecovery()'));
    expect(lobby, contains('_restoredPreservedSession = session.matchStarted'));
    expect(lobby, contains('initialNetworkMatchSnapshot: matchJson'));
  });

  test('Court17 M7D Local Dula still launches the selected Court through authoritative state', () {
    final lobby = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    expect(
      RegExp(r'final\s+courtId\s*=\s*session\.selectedCourt\s*;')
          .hasMatch(lobby),
      isTrue,
    );
    expect(
      RegExp(
        r'courtDefinition\s*:\s*BibayCourtManifest\.byId\s*\(\s*courtId\s*\)',
      ).hasMatch(lobby),
      isTrue,
    );
    expect(lobby, contains("'courtId': courtId"));
    expect(lobby, contains('DulaMatchSnapshotCodec.encode(match)'));
  });
}
