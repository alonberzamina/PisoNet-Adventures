import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_hex_affinity_registry.dart';

void main() {
  test('M43 confirmed Siquijor Village and Forest hexes activate Amoy Dugo', () {
    for (final hex in <int>[3, 5, 13, 21, 23]) {
      expect(
        SuroyBook1HexAffinityRegistry.hasVillageOrForest(
          mapId: 'siquijor',
          hex: hex,
        ),
        isTrue,
        reason: 'hex $hex',
      );
    }

    for (final hex in <int>[15, 19, 27, 28]) {
      expect(
        SuroyBook1HexAffinityRegistry.hasVillageOrForest(
          mapId: 'siquijor',
          hex: hex,
        ),
        isFalse,
        reason: 'hex $hex',
      );
    }
  });
}
