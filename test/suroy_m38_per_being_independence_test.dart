import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

void main() {
  test('M38 one allied Being does not consume another Being actions', () {
    var state = SuroyPveTurnState.begin(<String>['aswang', 'duwende']);
    state = state.consumeMove('aswang').consumeAttack('aswang');

    expect(state.canMove('aswang'), isFalse);
    expect(state.canAttack('aswang'), isFalse);
    expect(state.canMove('duwende'), isTrue);
    expect(state.canAttack('duwende'), isTrue);
  });
}
