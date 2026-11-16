import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';

void main() {
  test('M76.3 two-sided pressure uses literal left/right Court edges', () {
    for (final hex in SuroyBook1EndgameBiringanProfile.firstEntryEdge) {
      expect(SuroyHexRules.coordinates(hex).$2, 0);
    }
    for (final hex in SuroyBook1EndgameBiringanProfile.oppositeEntryEdge) {
      expect(SuroyHexRules.coordinates(hex).$2, 9);
    }
  });
}
