import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';

void main() {
  test('M28 Hold Ground completes after the authored number of held rounds', () {
    const engine = SuroyObjectiveEngine();
    const definition = SuroyBook1ObjectiveCatalog.holdGroundSample;

    var state = engine.begin(definition);
    expect(state.status, SuroyObjectiveStatus.active);

    state = engine.advanceRound(
      definition,
      state,
      playerHoldingRequiredHex: true,
    );
    state = engine.advanceRound(
      definition,
      state,
      playerHoldingRequiredHex: true,
    );
    expect(state.status, SuroyObjectiveStatus.active);

    state = engine.advanceRound(
      definition,
      state,
      playerHoldingRequiredHex: true,
    );
    expect(state.status, SuroyObjectiveStatus.completed);
  });
}
