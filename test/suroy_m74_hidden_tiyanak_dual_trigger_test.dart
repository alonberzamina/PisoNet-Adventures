import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';

void main() {
  test('M74 Davao advances by hidden Tiyanak reveal or Wave 3 completion', () {
    const profile = SuroyBook1EndgameDavaoProfile();

    expect(profile.bossRevealed(const <int>{1}), isTrue);
    expect(
      profile.shouldTriggerClimax(
        discoveredHexes: const <int>{1},
        completedHoldRounds: 0,
      ),
      isTrue,
    );
    expect(
      profile.shouldTriggerClimax(
        discoveredHexes: const <int>{},
        completedHoldRounds: 3,
      ),
      isTrue,
    );
    expect(
      profile.shouldTriggerClimax(
        discoveredHexes: const <int>{},
        completedHoldRounds: 2,
      ),
      isFalse,
    );
  });
}
