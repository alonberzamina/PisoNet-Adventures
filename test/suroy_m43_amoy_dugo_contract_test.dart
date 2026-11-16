import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_contract.dart';

void main() {
  test('M43 Amoy Dugo bonus remains exactly +8 damage', () {
    expect(SuroyAswangSkillContract.amoyDugoBonusDamage, 8);
  });
}
