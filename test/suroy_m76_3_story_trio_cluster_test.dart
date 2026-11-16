import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';

void main() {
  test('M76.3 Story trio starts adjacent to Kapre on the Suroy lattice', () {
    final neighbors = SuroyHexRules.adjacentHexes(
      SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
    );

    expect(neighbors, contains(SuroyBook1EndgameDavaoProfile.aswangStartHex));
    expect(neighbors, contains(SuroyBook1EndgameDavaoProfile.tikbalangStartHex));
    expect(neighbors, contains(SuroyBook1EndgameDavaoProfile.duwendeStartHex));
  });
}
