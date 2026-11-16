import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';

void main() {
  test('M76 Biringan healing affinity remains Kapre plus six adjacent hexes', () {
    expect(
      SuroyBook1EndgameBiringanProfile.healingAffinityHexes,
      <int>{13, 14, 15, 17, 18, 20, 22},
    );
    expect(SuroyBook1EndgameBiringanProfile.healingAffinityHexes.length, 7);
  });
}
