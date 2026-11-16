import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_contract.dart';

void main() {
  test('M45 canonical Kapre active-skill values stay locked', () {
    expect(SuroyKapreSkillContract.hampasDamage, 32);
    expect(SuroyKapreSkillContract.hampasRange, 1);
    expect(SuroyKapreSkillContract.usokDamage, 0);
    expect(SuroyKapreSkillContract.usokRange, 3);
    expect(SuroyKapreSkillContract.usokFootprintSize, 7);
    expect(SuroyKapreSkillContract.usokDurationRoundTransitions, 2);
  });
}
