import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';

void main() {
  test('M74 Davao fails on Kapre or any canonical trio defeat', () {
    const profile = SuroyBook1EndgameDavaoProfile();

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
