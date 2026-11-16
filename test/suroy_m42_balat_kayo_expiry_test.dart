import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';

void main() {
  test('M42 Balat-Kayo survives the GABA phase and expires at next player round', () {
    var state = const SuroyAswangSkillState()
        .activateBalatKayo('aswang', 4);

    expect(state.isBalatKayoActive('aswang'), isTrue);

    state = state.beginPlayerRound(5);
    expect(state.isBalatKayoActive('aswang'), isFalse);
    expect(state.isBalatKayoOnCooldown('aswang', 5), isTrue);
  });
}
