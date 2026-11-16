import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_hex_affinity_registry.dart';

void main() {
  test('M43 does not invent Davao or Biringan affinities', () {
    expect(
      SuroyBook1HexAffinityRegistry.hasVillageOrForest(
        mapId: 'davao',
        hex: 3,
      ),
      isFalse,
    );
    expect(
      SuroyBook1HexAffinityRegistry.hasVillageOrForest(
        mapId: 'biringan',
        hex: 3,
      ),
      isFalse,
    );
  });
}
