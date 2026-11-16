import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court17_biringan_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';

void main() {
  test('Court17 M1 preserves Court15 3x10 exact-hex foundation', () {
    expect(Court17BiringanHexMatrix.hexes, hasLength(30));

    final globals =
        Court17BiringanHexMatrix.hexes.map((hex) => hex.globalHex).toSet();
    expect(globals, hasLength(30));
    expect(globals.every(HexEngagementRules.isValidHex), isTrue);
  });

  test('Court17 M1 uses five six-hex biome identities', () {
    for (final biome in Court17BiringanBiome.values) {
      expect(
        Court17BiringanHexMatrix.hexesForBiome(biome),
        hasLength(6),
        reason: biome.name,
      );
    }
  });

  test('Court17 M1 locks approved Biringan biome order', () {
    expect(
      Court17BiringanHexMatrix.at(0, 0).biome,
      Court17BiringanBiome.ancientBaleteForest,
    );
    expect(
      Court17BiringanHexMatrix.at(2, 1).biome,
      Court17BiringanBiome.vanishingRoad,
    );
    expect(
      Court17BiringanHexMatrix.at(2, 3).biome,
      Court17BiringanBiome.hiddenCity,
    );
    expect(
      Court17BiringanHexMatrix.at(2, 5).biome,
      Court17BiringanBiome.mirrorRiver,
    );
    expect(
      Court17BiringanHexMatrix.at(2, 7).biome,
      Court17BiringanBiome.vanishingCemetery,
    );
  });

  test('Court17 M1 contains no Coast and only one Forest biome identity', () {
    expect(
      Court17BiringanHexMatrix.hexes.any(
        (hex) => hex.primaryAffinity == AffinityType.coast,
      ),
      isFalse,
    );

    final forestBiomes = Court17BiringanBiome.values.where((biome) {
      final hexes = Court17BiringanHexMatrix.hexesForBiome(biome);
      return hexes.isNotEmpty &&
          hexes.every(
            (hex) => Court17BiringanHexMatrix
                .affinitiesAtGlobalHex(hex)
                .contains(AffinityType.forest),
          );
    }).toList();

    expect(forestBiomes, <Court17BiringanBiome>[
      Court17BiringanBiome.ancientBaleteForest,
    ]);
  });

  test('Court17 M1 does not use retired Hidden Palace identity', () {
    expect(
      Court17BiringanBiome.values.map((value) => value.name),
      isNot(contains('hiddenPalace')),
    );
  });
}
