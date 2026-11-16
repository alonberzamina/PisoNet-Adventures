import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';

void main() {
  test('M76 Biringan authors opposite entry edges and three pressure waves', () {
    expect(SuroyBook1EndgameBiringanProfile.firstEntryEdge, <int>{0, 2, 4});
    expect(SuroyBook1EndgameBiringanProfile.oppositeEntryEdge, <int>{25, 27, 29});
    final waves = SuroyBook1EndgameBiringanProfile.pressure.waves;
    expect(waves.length, 3);
    expect(waves.map((wave) => wave.sequence), <int>[1, 2, 3]);
  });
}
