import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

void main() {
  test('M73 supports offensive fog reveal or defensive Wave 3 completion', () {
    const contract = SuroyBook1EndgameSiegeContract();

    expect(
      contract.shouldTriggerCourtClimax(
        bossFogRevealed: true,
        completedHoldRounds: 0,
      ),
      isTrue,
    );
    expect(
      contract.shouldTriggerCourtClimax(
        bossFogRevealed: false,
        completedHoldRounds: 3,
      ),
      isTrue,
    );
    expect(
      contract.shouldTriggerCourtClimax(
        bossFogRevealed: false,
        completedHoldRounds: 2,
      ),
      isFalse,
    );
  });
}
