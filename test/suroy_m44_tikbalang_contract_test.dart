import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_contract.dart';

void main() {
  test('M44 canonical Tikbalang values stay locked', () {
    expect(SuroyTikbalangSkillContract.sipaDamage, 28);
    expect(SuroyTikbalangSkillContract.sipaRange, 1);
    expect(SuroyTikbalangSkillContract.sipaPushHexes, 1);
    expect(SuroyTikbalangSkillContract.ligawNaLandasBonusDamage, 12);
    expect(SuroyTikbalangSkillContract.ikotIkotDamage, 0);
    expect(SuroyTikbalangSkillContract.ikotIkotRange, 2);
    expect(SuroyTikbalangSkillContract.ikotIkotReuseRounds, 2);
    expect(SuroyTikbalangSkillContract.hagisSangaDamage, 20);
    expect(SuroyTikbalangSkillContract.hagisSangaRange, 3);
  });
}
