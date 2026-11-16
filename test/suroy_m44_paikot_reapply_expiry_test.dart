import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

void main() {
  test('M44 Paikot reapplication does not extend and expires by R+2', () {
    var state = const SuroyTikbalangSkillState().useIkotIkot(
      runtimeId: 'tik_a',
      round: 4,
      enemyIds: const <String>['gaba'],
    );

    state = state.useIkotIkot(
      runtimeId: 'tik_b',
      round: 5,
      enemyIds: const <String>['gaba'],
    );

    expect(state.paikotIkotAppliedRoundByEnemy['gaba'], 4);
    expect(state.beginPlayerRound(5).hasPaikotIkot('gaba'), isTrue);
    expect(state.beginPlayerRound(6).hasPaikotIkot('gaba'), isFalse);
  });
}
