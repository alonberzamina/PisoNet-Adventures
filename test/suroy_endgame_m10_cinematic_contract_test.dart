import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_cinematic_contract.dart';

void main() {
  test('M10 cinematic timing keeps Tribute and legendary beats presentation-only', () {
    const timing = SuroyEndgameCinematicTiming();
    expect(timing.tributeVow, isNot(Duration.zero));
    expect(timing.legendaryCue, isNot(Duration.zero));
    expect(timing.delayFor(SuroyEndgameCinematicStage.idle), Duration.zero);
    expect(timing.delayFor(SuroyEndgameCinematicStage.complete), Duration.zero);
  });
}
