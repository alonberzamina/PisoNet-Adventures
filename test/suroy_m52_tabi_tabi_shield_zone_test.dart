import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M52 Tabi-Tabi Po shields Duwende and adjacent allied Beings only', () {
    const duwende = SuroyPlayerBeing(
      runtimeId: 'duwende',
      kind: SuroyPlayerBeingKind.duwende,
      hex: 10,
      maxHp: 30,
      hp: 30,
      attackDamage: 10,
      attackRange: 1,
    );
    const near = SuroyPlayerBeing(
      runtimeId: 'near',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 11,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );
    const far = SuroyPlayerBeing(
      runtimeId: 'far',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 20,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );

    final result = const SuroyDuwendeSkillRuntime().useTabiTabiPo(
      attacker: duwende,
      partyState: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'duwende': duwende,
          'near': near,
          'far': far,
        },
      ),
      skillState: const SuroyDuwendeSkillState(),
      round: 1,
      adjacency: const <int, Set<int>>{
        10: <int>{9, 11, 12, 13},
      },
    );

    expect(result.protectedBeingIds, containsAll(<String>['duwende', 'near']));
    expect(result.protectedBeingIds, isNot(contains('far')));
    expect(result.skillState.shieldFor('duwende'), 8);
    expect(result.skillState.shieldFor('near'), 8);
  });
}
