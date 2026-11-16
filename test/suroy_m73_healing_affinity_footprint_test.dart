import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

void main() {
  test('M73 Kapre healing footprint is anchor plus existing adjacent hexes', () {
    const contract = SuroyBook1EndgameSiegeContract();
    final zone = contract.healingAffinityHexes(
      kapreAnchorHex: 15,
      adjacentHexes: const <int>[8, 9, 14, 16, 21, 22],
    );

    expect(zone, <int>{8, 9, 14, 15, 16, 21, 22});
  });
}
