import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

void main() {
  test('M38 permits attack then move as well as move then attack', () {
    var attackFirst = SuroyPveTurnState.begin(<String>['ally']);
    attackFirst = attackFirst.consumeAttack('ally');
    expect(attackFirst.canMove('ally'), isTrue);
    expect(attackFirst.canAttack('ally'), isFalse);

    var moveFirst = SuroyPveTurnState.begin(<String>['ally']);
    moveFirst = moveFirst.consumeMove('ally');
    expect(moveFirst.canMove('ally'), isFalse);
    expect(moveFirst.canAttack('ally'), isTrue);
  });
}
