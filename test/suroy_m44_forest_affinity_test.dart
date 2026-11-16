import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_hex_affinity_registry.dart';

void main() {
  test('M44 Ligaw uses Forest only, not Village-only affinity', () {
    expect(
      SuroyBook1HexAffinityRegistry.hasForest(
        mapId: 'siquijor',
        hex: 5,
      ),
      isTrue,
    );
    expect(
      SuroyBook1HexAffinityRegistry.hasForest(
        mapId: 'siquijor',
        hex: 3,
      ),
      isFalse,
    );
    expect(
      SuroyBook1HexAffinityRegistry.hasForest(
        mapId: 'siquijor',
        hex: 21,
      ),
      isTrue,
    );
  });
}
