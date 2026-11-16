import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';

void main() {
  test('M76 preserves Story failure on Kapre or canonical trio defeat', () {
    const profile = SuroyBook1EndgameBiringanProfile();

    expect(
      profile.isStoryFailure(
        kapreDefeated: true,
        defeatedBeingKinds: const <String>{},
      ),
      isTrue,
    );
    for (final being in const <String>{'aswang', 'tikbalang', 'duwende'}) {
      expect(
        profile.isStoryFailure(
          kapreDefeated: false,
          defeatedBeingKinds: <String>{being},
        ),
        isTrue,
      );
    }
  });
}
