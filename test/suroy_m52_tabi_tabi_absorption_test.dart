import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';

void main() {
  test('M52 shield blocks up to 8 from one successful damaging attack and is consumed', () {
    final state = const SuroyDuwendeSkillState().useTabiTabiPo(
      runtimeId: 'duwende',
      round: 1,
      protectedBeingIds: const <String>{'ally'},
    );

    final first = state.absorbDamage(runtimeId: 'ally', damage: 20);
    expect(first.blockedDamage, 8);
    expect(first.damageAfterShield, 12);
    expect(first.state.shieldFor('ally'), 0);

    final second = first.state.absorbDamage(runtimeId: 'ally', damage: 20);
    expect(second.blockedDamage, 0);
    expect(second.damageAfterShield, 20);
  });

  test('M52 unused Tabi-Tabi Po shield expires at next player round', () {
    final state = const SuroyDuwendeSkillState().useTabiTabiPo(
      runtimeId: 'duwende',
      round: 1,
      protectedBeingIds: const <String>{'ally'},
    );

    expect(state.afterRoundTransition().shieldFor('ally'), 0);
  });
}
