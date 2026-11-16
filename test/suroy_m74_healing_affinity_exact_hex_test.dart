import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';

void main() {
  test('M74 healing affinity is Kapre anchor plus all six adjacent hexes', () {
    expect(
      SuroyBook1EndgameDavaoProfile.healingAffinityHexes,
      <int>{13, 14, 15, 17, 18, 20, 22},
    );
    expect(SuroyBook1EndgameDavaoProfile.healingAffinityHexes.length, 7);
  });
}
