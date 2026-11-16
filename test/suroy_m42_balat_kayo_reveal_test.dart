import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';

void main() {
  test('M42 forced reveal removes disguise without refunding cooldown', () {
    final used = const SuroyAswangSkillState()
        .activateBalatKayo('aswang', 4);
    final revealed = used.revealBalatKayo('aswang');

    expect(revealed.isBalatKayoActive('aswang'), isFalse);
    expect(revealed.isBalatKayoOnCooldown('aswang', 5), isTrue);
    expect(revealed.balatKayoReadyRound('aswang'), 6);
  });
}
