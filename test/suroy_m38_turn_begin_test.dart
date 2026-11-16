import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

void main() {
  test('M38 starts round one with move and attack ready for each Being', () {
    final state = SuroyPveTurnState.begin(<String>['a', 'b']);

    expect(state.round, 1);
    expect(state.phase, SuroyPveTurnPhase.player);
    expect(state.canMove('a'), isTrue);
    expect(state.canAttack('a'), isTrue);
    expect(state.canMove('b'), isTrue);
    expect(state.canAttack('b'), isTrue);
  });
}
