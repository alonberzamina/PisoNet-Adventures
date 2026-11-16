import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';

void main() {
  test('M76.16.6.4 isolated Suroy Dula combat distance matches Dula 3x10 mapping', () {
    const rules = SuroyDulaPveCombatRules();

    // Same-row neighbors in Dula's legacy global ID mapping.
    expect(rules.hexDistance3x10(10, 11), 1);

    // The existing Sirena M53 fixture is Dula Range 2: exact-hex distance 3.
    expect(rules.hexDistance3x10(10, 17), 3);

    // Invalid global IDs stay safely unreachable.
    expect(rules.hexDistance3x10(-1, 0), 999);
    expect(rules.hexDistance3x10(0, 30), 999);
  });
}
