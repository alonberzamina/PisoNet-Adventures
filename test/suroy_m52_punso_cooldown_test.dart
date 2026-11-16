import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';

void main() {
  test('M52 Punso follows R used R+1 blocked R+2 ready', () {
    final state = const SuroyDuwendeSkillState().usePunso(
      runtimeId: 'duwende',
      round: 3,
    );

    expect(state.isPunsoOnCooldown('duwende', 3), isTrue);
    expect(state.isPunsoOnCooldown('duwende', 4), isTrue);
    expect(state.isPunsoOnCooldown('duwende', 5), isFalse);
  });
}
