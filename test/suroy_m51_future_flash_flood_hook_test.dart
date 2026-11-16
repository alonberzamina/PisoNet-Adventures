import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_terrain_dispersion.dart';

void main() {
  test('M51 generic terrain dispersion can be reused by future Flash Flood state', () {
    const dispersion = SuroyTerrainDispersion(
      affectedHexes: <int>{10, 11, 12},
    );

    expect(dispersion.overlaps(const <int>{12, 13, 14}), isTrue);
    expect(dispersion.overlaps(const <int>{20, 21}), isFalse);
  });
}
