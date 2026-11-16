import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M73 endgame siege reuses the existing Hold Ground objective contract', () {
    const contract = SuroyBook1EndgameSiegeContract();
    final objective = contract.objectiveFor(
      court: SuroyBook1EndgameCourt.davao,
      kapreAnchorHex: 15,
    );

    expect(objective.kind, SuroyObjectiveKind.holdGround);
    expect(objective.source, SuroyObjectiveSource.book1Story);
    expect(objective.title, 'Hold the Ground');
    expect(objective.holdHexes, <int>{15});
    expect(objective.holdRounds, 3);
    expect(objective.wavesEnabled, isTrue);
  });
}
