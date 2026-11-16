import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';

void main() {
  test('M45/M77.33 Hampas footprint is primary adjacent hex plus exact shared flanks', () {
    const runtime = SuroyKapreSkillRuntime();

    const kapreHex = 13;
    const targetHex = 14;

    expect(SuroyHexRules.adjacentHexes(kapreHex), contains(targetHex));

    final expected = <int>{
      targetHex,
      ...SuroyHexRules.adjacentHexes(kapreHex)
          .intersection(SuroyHexRules.adjacentHexes(targetHex)),
    };

    expect(expected, <int>{12, 14, 15});
    expect(
      runtime.hampasAffectedHexes(
        kapreHex: kapreHex,
        targetHex: targetHex,
      ),
      expected,
    );
  });

  test('M45/M77.33 Hampas rejects non-adjacent primary target', () {
    const runtime = SuroyKapreSkillRuntime();

    expect(
      runtime.hampasAffectedHexes(
        kapreHex: 13,
        targetHex: 10,
      ),
      isEmpty,
    );
  });
}