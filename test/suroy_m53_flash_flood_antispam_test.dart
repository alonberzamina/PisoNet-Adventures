import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  test('M53 same Sirena cannot create a second active Flash Flood', () {
    const sirena = SuroyPlayerBeing(
      runtimeId: 'sirena',
      kind: SuroyPlayerBeingKind.sirena,
      hex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 10,
      attackRange: 1,
    );
    final state = const SuroySirenaSkillState().activateFlashFlood(
      runtimeId: 'sirena',
      centerHex: 10,
      hexes: const <int>{6, 7, 9, 10, 11, 12, 13},
    );

    final result = const SuroySirenaSkillRuntime().useFlashFlood(
      attacker: sirena,
      skillState: state,
      targetHex: 13,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    expect(result.applied, isFalse);
    expect(result.kind, SuroySirenaSkillResultKind.activeTerrain);
  });
}
