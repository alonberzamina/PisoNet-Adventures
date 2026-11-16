import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';

void main() {
  test('M46 Nakaugat heals exactly 8 HP per new round', () {
    expect(SuroyKapreNakaugat.healPerNewRound, 8);
  });
}
