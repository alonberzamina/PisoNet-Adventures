import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  test('M53 Flash Flood lasts two round transitions and one field per Sirena', () {
    var state = const SuroySirenaSkillState().activateFlashFlood(
      runtimeId: 'sirena',
      centerHex: 10,
      hexes: const <int>{6, 7, 9, 10, 11, 12, 13},
    );

    expect(state.hasActiveFlashFlood('sirena'), isTrue);
    expect(state.waterHexes.length, 7);

    state = state.afterRoundTransition();
    expect(state.hasActiveFlashFlood('sirena'), isTrue);

    state = state.afterRoundTransition();
    expect(state.hasActiveFlashFlood('sirena'), isFalse);
  });
}
