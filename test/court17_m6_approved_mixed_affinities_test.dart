import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court17_biringan_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_exact_hex_terrain_resolver.dart';

int _globalHexForDisplay(int display) {
  final row = (display - 1) ~/ 10;
  final column = (display - 1) % 10;
  final zone = column ~/ 2;
  final local = (2 - row) * 2 + (column % 2);
  return zone * 6 + local;
}

void main() {
  const expected = <int, Set<AffinityType>>{
    1: {AffinityType.forest},
    2: {AffinityType.forest},
    3: {AffinityType.forest},
    4: {AffinityType.village},
    5: {AffinityType.village},
    6: {AffinityType.clearing},
    7: {AffinityType.clearing},
    8: {AffinityType.water},
    9: {AffinityType.water},
    10: {AffinityType.enchanted},
    11: {AffinityType.forest},
    12: {AffinityType.forest},
    13: {AffinityType.village, AffinityType.forest},
    14: {AffinityType.forest, AffinityType.water},
    15: {AffinityType.water, AffinityType.village},
    16: {AffinityType.water, AffinityType.clearing},
    17: {AffinityType.water},
    18: {AffinityType.village, AffinityType.forest},
    19: {AffinityType.enchanted},
    20: {AffinityType.enchanted},
    21: {AffinityType.forest},
    22: {AffinityType.village},
    23: {AffinityType.village},
    24: {AffinityType.clearing},
    25: {AffinityType.village, AffinityType.forest},
    26: {AffinityType.village, AffinityType.water},
    27: {AffinityType.village, AffinityType.water},
    28: {AffinityType.village, AffinityType.forest},
    29: {AffinityType.enchanted},
    30: {AffinityType.enchanted},
  };

  test('Court17 M6.1 locks approved affinities for visible hexes 1-30', () {
    for (var display = 1; display <= 30; display++) {
      final global = _globalHexForDisplay(display);
      expect(
        Court17BiringanHexMatrix.affinitiesAtGlobalHex(global),
        expected[display],
        reason: 'visible hex $display / global hex $global',
      );
    }
  });

  test('Court17 M6.1 locks the nine approved mixed-affinity hexes', () {
    const mixed = <int, Set<AffinityType>>{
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

    for (final entry in mixed.entries) {
      expect(
        Court17BiringanHexMatrix.affinitiesAtGlobalHex(
          _globalHexForDisplay(entry.key),
        ),
        entry.value,
        reason: 'visible hex ${entry.key}',
      );
    }
  });

  test('Court17 M6.1 resolver consumes the same approved affinity sets', () {
    final court = CourtRegistry.biringanHexCourt17;

    for (var display = 1; display <= 30; display++) {
      final global = _globalHexForDisplay(display);
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: global,
        ),
        expected[display],
        reason: 'resolver visible hex $display',
      );
    }
  });
}
