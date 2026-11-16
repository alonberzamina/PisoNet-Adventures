import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M76 Biringan reuses Hold Ground with center formation', () {
    expect(SuroyBook1EndgameBiringanProfile.objective.kind, SuroyObjectiveKind.holdGround);
    expect(SuroyBook1EndgameBiringanProfile.objective.holdRounds, 3);
    expect(SuroyBook1EndgameBiringanProfile.objective.wavesEnabled, isTrue);
    expect(SuroyBook1EndgameBiringanProfile.kapreAnchorHex, 15);
    expect(SuroyBook1EndgameBiringanProfile.aswangStartHex, 14);
    expect(SuroyBook1EndgameBiringanProfile.tikbalangStartHex, 20);
    expect(SuroyBook1EndgameBiringanProfile.duwendeStartHex, 17);
  });
}
