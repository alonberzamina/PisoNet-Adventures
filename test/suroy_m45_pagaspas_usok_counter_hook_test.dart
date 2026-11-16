import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';

void main() {
  test('M45 overlapping Pagaspas-style dispersion removes the whole Usok cloud', () {
    final state = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );

    expect(
      state.disperseUsokOverlapping(const <int>{14, 17}).hasActiveUsok,
      isFalse,
    );

    expect(
      state.disperseUsokOverlapping(const <int>{20, 23}).hasActiveUsok,
      isTrue,
    );
  });
}
