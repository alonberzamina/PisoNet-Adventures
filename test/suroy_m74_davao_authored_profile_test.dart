import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M74 Davao uses existing Hold Ground with the authored center formation', () {
    expect(SuroyBook1EndgameDavaoProfile.objective.kind, SuroyObjectiveKind.holdGround);
    expect(SuroyBook1EndgameDavaoProfile.objective.holdRounds, 3);
    expect(SuroyBook1EndgameDavaoProfile.objective.wavesEnabled, isTrue);
    expect(SuroyBook1EndgameDavaoProfile.kapreAnchorHex, 15);
    expect(SuroyBook1EndgameDavaoProfile.aswangStartHex, 14);
    expect(SuroyBook1EndgameDavaoProfile.tikbalangStartHex, 20);
    expect(SuroyBook1EndgameDavaoProfile.duwendeStartHex, 17);
  });
}
