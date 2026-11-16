import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

void main() {
  test('M38 move and attack are each usable once per Being per round', () {
    var state = SuroyPveTurnState.begin(<String>['ally']);

    state = state.consumeMove('ally');
    expect(state.canMove('ally'), isFalse);
    expect(state.canAttack('ally'), isTrue);

    state = state.consumeAttack('ally');
    expect(state.canMove('ally'), isFalse);
    expect(state.canAttack('ally'), isFalse);

    expect(identical(state.consumeMove('ally'), state), isTrue);
    expect(identical(state.consumeAttack('ally'), state), isTrue);
  });
}
