import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_fog_of_war.dart';

void main() {
  test('M18 visibility uses host map adjacency rather than Dula geometry', () {
    const adjacency = <int, Set<int>>{
      0: <int>{1},
      1: <int>{0, 2, 3},
      2: <int>{1},
      3: <int>{1, 4},
      4: <int>{3},
    };

    final visible = const SuroyHexVisibilityService().visibleWithin(
      originHex: 0,
      radius: 2,
      adjacency: adjacency,
    );

    expect(visible, <int>{0, 1, 2, 3});
    expect(visible, isNot(contains(4)));
  });
}
