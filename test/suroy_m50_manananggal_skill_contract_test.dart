import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_contract.dart';

void main() {
  test('M50 Manananggal Suroy skill identities and first-pass tuning are explicit', () {
    expect(SuroyManananggalSkillContract.dagitId, 'manananggal_talon_slash');
    expect(SuroyManananggalSkillContract.dagitName, 'Dagit');
    expect(SuroyManananggalSkillContract.dagitDamage, 31);
    expect(SuroyManananggalSkillContract.dagitRange, 1);

    expect(SuroyManananggalSkillContract.hagupitId, 'manananggal_viscera_lash');
    expect(SuroyManananggalSkillContract.hagupitName, 'Hagupit');
    expect(SuroyManananggalSkillContract.hagupitDamage, 25);
    expect(SuroyManananggalSkillContract.hagupitRange, 2);

    expect(SuroyManananggalSkillContract.pagaspasId, 'manananggal_pagaspas');
  });
}
