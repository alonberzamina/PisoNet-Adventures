import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M39 status state expires exactly after the affected enemy turn', () {
    var state = const SuroyPveStatusState()
        .disableAttackForTurns('enemy', 1);

    expect(state.attackDisabled('enemy'), isTrue);
    state = state.afterEnemyTurn('enemy');
    expect(state.attackDisabled('enemy'), isFalse);
  });
}
