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
  final court = CourtRegistry.biringanHexCourt17;

  test('Court17 M3 exact-hex resolver delegates to the Court17 matrix', () {
    for (var globalHex = 0; globalHex < 30; globalHex++) {
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: globalHex,
        ),
        Court17BiringanHexMatrix.affinitiesAtGlobalHex(globalHex),
        reason: 'global hex $globalHex',
      );
    }
  });

  test('Court17 M3 Mirror River retains Water authority on approved Water hexes', () {
    // Visible hex 17 remains a pure Water hex after the M6 mixed-affinity update.
    final globalHex = _globalHexForDisplay(17);
    final affinities = CourtExactHexTerrainResolver.baseAffinitiesAt(
      court: court,
      globalHex: globalHex,
    );

    expect(affinities.contains(AffinityType.water), isTrue);
  });

  test('Court17 M3 supports approved mixed-affinity exact hexes', () {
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
      expect(
        CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: court,
          globalHex: _globalHexForDisplay(entry.key),
        ),
        entry.value,
        reason: 'visible hex ${entry.key}',
      );
    }
  });

  test('Court17 M3 keeps Enchanted authority on unchanged cemetery hexes', () {
    for (final display in <int>[10, 19, 20, 29, 30]) {
      final affinities = CourtExactHexTerrainResolver.baseAffinitiesAt(
        court: court,
        globalHex: _globalHexForDisplay(display),
      );
      expect(
        affinities.contains(AffinityType.enchanted),
        isTrue,
        reason: 'visible hex $display',
      );
    }
  });
}
