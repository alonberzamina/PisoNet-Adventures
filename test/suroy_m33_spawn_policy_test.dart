import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_spawn_policy.dart';

void main() {
  test('M33 spawn policy is deterministic and avoids reserved hexes', () {
    const policy = SuroyPveSpawnPolicy();
    const candidates = <int>[0, 1, 2, 27, 28, 29];

    final a = policy.chooseSpawnHexes(
      candidates: candidates,
      count: 3,
      seed: 33,
      occupiedHexes: <int>{0},
    );
    final b = policy.chooseSpawnHexes(
      candidates: candidates,
      count: 3,
      seed: 33,
      occupiedHexes: <int>{0},
    );

    expect(a, b);
    expect(a, isNot(contains(0)));
    expect(a, hasLength(3));
  });
}
