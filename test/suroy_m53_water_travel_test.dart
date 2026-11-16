import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';

void main() {
  test('M53 Water Travel requires a complete connected Water route', () {
    const adjacency = <int, Set<int>>{
      0: <int>{1},
      1: <int>{0, 2},
      2: <int>{1, 3},
      3: <int>{2},
    };

    final allowed = const SuroySirenaSkillRuntime().validateWaterTravel(
      originHex: 0,
      destinationHex: 3,
      adjacency: adjacency,
      waterHexes: const <int>{0, 1, 2, 3},
      blockedHexes: const <int>{},
    );
    expect(allowed.allowed, isTrue);
    expect(allowed.path, <int>[0, 1, 2, 3]);

    final broken = const SuroySirenaSkillRuntime().validateWaterTravel(
      originHex: 0,
      destinationHex: 3,
      adjacency: adjacency,
      waterHexes: const <int>{0, 1, 3},
      blockedHexes: const <int>{},
    );
    expect(broken.allowed, isFalse);
  });
}
