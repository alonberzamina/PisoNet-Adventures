import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';

void main() {
  test('M23 KAPTAN can be overwhelmed before Holy Rain completes', () {
    const service = SuroyBakunawaBattleService(
      rules: SuroyBakunawaBattleRules(initialKaptanGuard: 2),
    );
    var state = SuroyBakunawaBattleState.initial(service.rules);
    state = service
        .apply(state: state, action: SuroyBakunawaActionKind.beginBattle)
        .state;

    state = service
        .apply(
          state: state,
          action: SuroyBakunawaActionKind.applyKaptanPressure,
        )
        .state;
    expect(state.finished, isFalse);

    final outcome = service.apply(
      state: state,
      action: SuroyBakunawaActionKind.applyKaptanPressure,
    );
    expect(outcome.state.phase, SuroyBakunawaBattlePhase.failure);
    expect(outcome.state.failureReason, isNotNull);
  });
}
