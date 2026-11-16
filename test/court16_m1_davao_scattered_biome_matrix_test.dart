import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court16_davao_hex_matrix.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';

void main() {
  test('Court 16 M1 uses the Court 15 3x10 exact-hex foundation', () {
    expect(Court16DavaoHexMatrix.hexes, hasLength(30));
    expect(
      Court16DavaoHexMatrix.hexes.map((hex) => hex.globalHex).toSet(),
      hasLength(30),
    );

    for (final hex in Court16DavaoHexMatrix.hexes) {
      expect(hex.column, inInclusiveRange(0, 2));
      expect(hex.row, inInclusiveRange(0, 9));
      expect(
        hex.globalHex,
        HexEngagementRules.globalHexAt(hex.column, hex.row),
      );
    }
  });

  test('Court 16 M1 balances all five approved Davao biome identities', () {
    for (final biome in Court16DavaoBiome.values) {
      expect(
        Court16DavaoHexMatrix.hexesForBiome(biome),
        hasLength(6),
        reason: '$biome should own exactly six gameplay hexes in M1.',
      );
    }
  });

  test('Court 16 M1 keeps gameplay affinity explicit and scatter decorative', () {
    for (final hex in Court16DavaoHexMatrix.hexes) {
      final expected = switch (hex.biome) {
        Court16DavaoBiome.lowlandForest => AffinityType.forest,
        Court16DavaoBiome.foothillVillage => AffinityType.village,
        Court16DavaoBiome.mountainLake => AffinityType.water,
        Court16DavaoBiome.volcanicClearing => AffinityType.clearing,
        Court16DavaoBiome.highForest => AffinityType.forest,
      };
      expect(hex.primaryAffinity, expected);
      expect(
        Court16DavaoHexMatrix.affinitiesAtGlobalHex(hex.globalHex),
        switch (HexEngagementRules.displayNumber(hex.globalHex)) {
          4 => <AffinityType>{AffinityType.village, AffinityType.forest},
          15 => <AffinityType>{AffinityType.water, AffinityType.village},
          18 => <AffinityType>{AffinityType.clearing, AffinityType.forest},
          27 => <AffinityType>{AffinityType.clearing},
          _ => <AffinityType>{expected},
        },
      );
    }

    expect(
      Court16DavaoHexMatrix.hexes
          .where((hex) => hex.scatter != Court16DavaoScatter.none),
      isNotEmpty,
    );
  });

  test('Court 16 M1 uses stepped scattered transitions instead of five rigid bands', () {
    // Every transition row has more than one biome, proving the map edge
    // advances diagonally across Court 15's three columns.
    for (final row in <int>[1, 2, 3, 4, 5, 6, 7, 8]) {
      final rowBiomes = Court16DavaoHexMatrix.hexes
          .where((hex) => hex.row == row)
          .map((hex) => hex.biome)
          .toSet();
      expect(rowBiomes.length, greaterThan(1), reason: 'row $row');
    }
  });

  test('Court 16 M1 preserves readable lowland-to-highland progression', () {
    expect(
      Court16DavaoHexMatrix.at(1, 0).biome,
      Court16DavaoBiome.lowlandForest,
    );
    expect(
      Court16DavaoHexMatrix.at(1, 3).biome,
      Court16DavaoBiome.foothillVillage,
    );
    expect(
      Court16DavaoHexMatrix.at(1, 5).biome,
      Court16DavaoBiome.mountainLake,
    );
    expect(
      Court16DavaoHexMatrix.at(1, 7).biome,
      Court16DavaoBiome.volcanicClearing,
    );
    expect(
      Court16DavaoHexMatrix.at(1, 9).biome,
      Court16DavaoBiome.highForest,
    );
  });
}
