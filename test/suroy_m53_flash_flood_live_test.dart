import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  test('M53 center Flash Flood creates the normal seven-hex Water field', () {
    const sirena = SuroyPlayerBeing(
      runtimeId: 'sirena',
      kind: SuroyPlayerBeingKind.sirena,
      hex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 10,
      attackRange: 1,
    );

    final result = const SuroySirenaSkillRuntime().useFlashFlood(
      attacker: sirena,
      skillState: const SuroySirenaSkillState(),
      targetHex: 13,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
    );

    expect(result.applied, isTrue);
    expect(result.affectedHexes.length, 7);
    expect(result.skillState.hasActiveFlashFlood('sirena'), isTrue);
  });
}
