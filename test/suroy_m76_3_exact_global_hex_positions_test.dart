import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';

void main() {
  test('M76.3 Kapre footprint is Suroy-owned exact-hex adjacency', () {
    expect(SuroyBook1EndgameDavaoProfile.kapreAnchorHex, 15);
    expect(
      SuroyHexRules.adjacentHexes(
        SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
      ),
      SuroyBook1EndgameDavaoProfile.kapreAdjacentHexes,
    );
    expect(
      SuroyBook1EndgameBiringanProfile.kapreAdjacentHexes,
      SuroyBook1EndgameDavaoProfile.kapreAdjacentHexes,
    );
  });
}
