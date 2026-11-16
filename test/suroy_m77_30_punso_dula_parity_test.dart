import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_runtime.dart';

void main() {
  const runtime = SuroyDuwendeSkillRuntime();

  Set<int> dulaParityFootprint({
    required int originHex,
    required int targetHex,
  }) {
    if (!SuroyHexRules.isValidHex(originHex) ||
        !SuroyHexRules.isValidHex(targetHex) ||
        runtime.rules.hexDistance3x10(originHex, targetHex) > 2) {
      return const <int>{};
    }
    final neighbors = SuroyHexRules.adjacentHexes(targetHex)
        .where((hex) => hex != originHex)
        .toList()
      ..sort((a, b) {
        final distanceOrder = runtime.rules
            .hexDistance3x10(originHex, a)
            .compareTo(runtime.rules.hexDistance3x10(originHex, b));
        return distanceOrder != 0 ? distanceOrder : a.compareTo(b);
      });
    return <int>{targetHex, ...neighbors.take(2)};
  }

  test('M77.30 Punso footprint mirrors frozen Dula Court geometry', () {
    for (var origin = 0; origin < SuroyHexRules.hexCount; origin++) {
      for (var target = 0; target < SuroyHexRules.hexCount; target++) {
        expect(
          runtime.punsoAffectedHexes(
            originHex: origin,
            targetHex: target,
          ),
          dulaParityFootprint(originHex: origin, targetHex: target),
          reason: 'origin=$origin target=$target',
        );
      }
    }
  });

  test('M77.30 accessibility filtering cannot shrink Punso AOE geometry', () {
    final expected = runtime.punsoAffectedHexes(
      originHex: 0,
      targetHex: 4,
    );
    final artificiallyRestricted = runtime.punsoAffectedHexes(
      originHex: 0,
      targetHex: 4,
      accessibleHexes: const <int>[4],
    );

    expect(expected, <int>{2, 4, 5});
    expect(artificiallyRestricted, expected);
  });

  test('M77.30 invalid or out-of-range hexes remain rejected', () {
    expect(
      runtime.punsoAffectedHexes(originHex: 0, targetHex: 29),
      isEmpty,
    );
    expect(
      runtime.punsoAffectedHexes(originHex: -1, targetHex: 4),
      isEmpty,
    );
    expect(
      runtime.punsoAffectedHexes(originHex: 0, targetHex: 30),
      isEmpty,
    );
  });
}