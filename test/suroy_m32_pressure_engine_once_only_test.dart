import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';

void main() {
  test('M32 pressure engine emits an authored wave only once', () {
    const engine = SuroyObjectivePressureEngine();
    const profile = SuroyBook1ObjectivePressureCatalog.holdGround;
    const initial = SuroyObjectivePressureState();

    final first = engine.resolve(
      profile: profile,
      state: initial,
      trigger: SuroyObjectivePressureTrigger.onHoldProgress,
      progressSequence: 1,
    );
    expect(first.directives, hasLength(1));

    final repeated = engine.resolve(
      profile: profile,
      state: first.state,
      trigger: SuroyObjectivePressureTrigger.onHoldProgress,
      progressSequence: 1,
    );
    expect(repeated.directives, isEmpty);
  });
}
