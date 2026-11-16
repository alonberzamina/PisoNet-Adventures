import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tiyanak_skill_contract.dart';

void main() {
  test('M54 Tiyanak canonical Suroy contract is explicit', () {
    expect(SuroyTiyanakSkillContract.kagatId, 'tiyanak_kagat');
    expect(SuroyTiyanakSkillContract.kagatDamage, 10);
    expect(SuroyTiyanakSkillContract.kagatRange, 1);
    expect(SuroyTiyanakSkillContract.taeThrowId, 'tiyanak_tae_throw');
    expect(SuroyTiyanakSkillContract.taeThrowDamage, 0);
    expect(SuroyTiyanakSkillContract.taeThrowRange, 2);
    expect(SuroyTiyanakSkillContract.taeThrowAttackDisabledTurns, 1);
    expect(SuroyTiyanakSkillContract.bakhoId, 'tiyanak_cry');
    expect(SuroyTiyanakSkillContract.bakhoRadius, 1);
    expect(SuroyTiyanakSkillContract.bakhoHasSeparateCooldown, isFalse);
  });
}
