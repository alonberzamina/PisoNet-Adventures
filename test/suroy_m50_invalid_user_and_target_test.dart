import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M50 Manananggal attacks reject wrong user and missing target', () {
    const wrong = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 10,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    const mana = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 10,
      secondaryHex: 9,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const state = SuroyPveRuntimeState();

    final wrongResult = const SuroyManananggalSkillRuntime().useDagit(
      attacker: wrong,
      pveState: state,
      targetId: 'none',
    );
    final missingResult = const SuroyManananggalSkillRuntime().useHagupit(
      attacker: mana,
      pveState: state,
      targetId: 'none',
    );

    expect(wrongResult.kind, SuroyManananggalSkillResultKind.invalidUser);
    expect(missingResult.kind, SuroyManananggalSkillResultKind.invalidTarget);
  });
}
