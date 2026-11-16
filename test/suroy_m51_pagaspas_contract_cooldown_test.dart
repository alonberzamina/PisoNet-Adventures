import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';

void main() {
  test('M51 Pagaspas is radius 1, push 1, R used R+1 blocked R+2 ready', () {
    expect(SuroyManananggalSkillContract.pagaspasRadius, 1);
    expect(SuroyManananggalSkillContract.pagaspasPushHexes, 1);
    expect(SuroyManananggalSkillContract.pagaspasReuseRounds, 2);

    final used = const SuroyManananggalSkillState().usePagaspas(
      runtimeId: 'mana',
      round: 4,
    );

    expect(used.isPagaspasOnCooldown('mana', 4), isTrue);
    expect(used.isPagaspasOnCooldown('mana', 5), isTrue);
    expect(used.isPagaspasOnCooldown('mana', 6), isFalse);
    expect(used.pagaspasReadyRound('mana'), 6);
  });
}
