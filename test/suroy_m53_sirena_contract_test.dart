import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_contract.dart';

void main() {
  test('M53 Sirena canonical Suroy contract is explicit', () {
    expect(SuroySirenaSkillContract.buntotHampasId, 'sirena_claw');
    expect(SuroySirenaSkillContract.buntotHampasDamage, 28);
    expect(SuroySirenaSkillContract.flashFloodId, 'sirena_water_lash');
    expect(SuroySirenaSkillContract.flashFloodMaximumHexes, 7);
    expect(SuroySirenaSkillContract.flashFloodDurationRoundTransitions, 2);
    expect(SuroySirenaSkillContract.luringSongId, 'sirena_luring_song');
    expect(SuroySirenaSkillContract.luringSongRange, 3);
    expect(SuroySirenaSkillContract.luringSongReuseRounds, 2);
    expect(SuroySirenaSkillContract.waterTravelMaxHexes, 3);
  });
}
