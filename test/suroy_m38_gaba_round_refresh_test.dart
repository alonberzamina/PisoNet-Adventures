import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

void main() {
  test('M38 GABA phase advances the round and refreshes active Being actions', () {
    var state = SuroyPveTurnState.begin(<String>['a', 'b']);
    state = state.consumeMove('a').consumeAttack('b');
    state = state.beginGabaPhase();

    expect(state.phase, SuroyPveTurnPhase.gaba);
    expect(state.canMove('a'), isFalse);
    expect(state.canAttack('b'), isFalse);

    state = state.beginNextRound(<String>['a', 'b']);

    expect(state.round, 2);
    expect(state.phase, SuroyPveTurnPhase.player);
    expect(state.canMove('a'), isTrue);
    expect(state.canAttack('a'), isTrue);
    expect(state.canMove('b'), isTrue);
    expect(state.canAttack('b'), isTrue);
  });
}
