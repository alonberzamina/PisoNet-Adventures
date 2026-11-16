import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

void main() {
  test('M76 progresses on hidden Manananggal reveal or Wave 3 completion', () {
    expect(
      SuroyBook1EndgameBiringanProfile.boss,
      SuroyBook1EndgameBoss.manananggal,
    );
    const profile = SuroyBook1EndgameBiringanProfile();

    expect(profile.bossRevealed(const <int>{28}), isTrue);
    expect(
      profile.shouldTriggerClimax(
        discoveredHexes: const <int>{28},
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
