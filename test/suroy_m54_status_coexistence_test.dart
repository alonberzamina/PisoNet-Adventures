import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M54 Tae Throw attack denial coexists with Punso movement denial', () {
    final status = const SuroyPveStatusState()
        .disableAttackForTurns('gaba', 1)
        .disableMovementForTurns('gaba', 1);

    expect(status.attackDisabled('gaba'), isTrue);
    expect(status.movementDisabled('gaba'), isTrue);

    final after = status.afterEnemyTurn('gaba');
    expect(after.attackDisabled('gaba'), isFalse);
    expect(after.movementDisabled('gaba'), isFalse);
  });
}
