import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M51 Pagaspas dispersion is centered on Upper Body, not Lower Body', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 20,
      secondaryHex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );

    final result = const SuroyManananggalSkillRuntime().usePagaspas(
      attacker: attacker,
      pveState: const SuroyPveRuntimeState(),
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: attacker.occupiedHexes,
    );

    expect(result.applied, isTrue);
    expect(result.dispersion.affectedHexes, contains(20));
    expect(result.dispersion.affectedHexes, isNot(contains(10)));
  });
}
