import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  test('M53 Luring Song follows R used R+1 blocked R+2 ready', () {
    final state = const SuroySirenaSkillState().useLuringSong(
      runtimeId: 'sirena',
      round: 4,
    );

    expect(state.isLuringSongOnCooldown('sirena', 4), isTrue);
    expect(state.isLuringSongOnCooldown('sirena', 5), isTrue);
    expect(state.isLuringSongOnCooldown('sirena', 6), isFalse);
  });
}
