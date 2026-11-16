import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_contract.dart';

void main() {
  test('M52 Duwende canonical identities and Suroy tuning are explicit', () {
    expect(SuroyDuwendeSkillContract.pitikBatoId, 'duwende_stone_toss');
    expect(SuroyDuwendeSkillContract.pitikBatoDamage, 16);
    expect(SuroyDuwendeSkillContract.pitikBatoAffinityDamage, 22);
    expect(SuroyDuwendeSkillContract.punsoId, 'duwende_earth_ripple');
    expect(SuroyDuwendeSkillContract.tabiTabiPoId, 'duwende_tabi_tabi_po');
    expect(SuroyDuwendeSkillContract.tabiTabiShield, 8);
    expect(SuroyDuwendeSkillContract.reuseRounds, 2);
  });
}
