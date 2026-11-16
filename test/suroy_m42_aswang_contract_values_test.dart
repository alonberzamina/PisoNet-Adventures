import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_contract.dart';

void main() {
  test('M42 approved Aswang active-skill values stay locked', () {
    expect(SuroyAswangSkillContract.kalmotDamage, 36);
    expect(SuroyAswangSkillContract.kalmotRange, 1);
    expect(SuroyAswangSkillContract.tikTikDamage, 27);
    expect(SuroyAswangSkillContract.tikTikRange, 2);
    expect(SuroyAswangSkillContract.tikTikHeal, 8);
    expect(SuroyAswangSkillContract.balatKayoReuseRounds, 2);
  });
}
