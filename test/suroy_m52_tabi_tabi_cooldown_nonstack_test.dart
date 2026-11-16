import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';

void main() {
  test('M52 Tabi-Tabi Po is non-stacking and follows two-round reuse', () {
    var state = const SuroyDuwendeSkillState().useTabiTabiPo(
      runtimeId: 'duwende',
      round: 2,
      protectedBeingIds: const <String>{'ally'},
    );
    state = state.useTabiTabiPo(
      runtimeId: 'duwende',
      round: 2,
      protectedBeingIds: const <String>{'ally'},
    );

    expect(state.shieldFor('ally'), 8);
    expect(state.isTabiTabiOnCooldown('duwende', 2), isTrue);
    expect(state.isTabiTabiOnCooldown('duwende', 3), isTrue);
    expect(state.isTabiTabiOnCooldown('duwende', 4), isFalse);
  });
}
