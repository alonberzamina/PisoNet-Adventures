import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

void main() {
  test('M73 locks Davao Biringan Siquijor and their hidden GABA bosses', () {
    expect(
      SuroyBook1EndgameSiegeContract.courtOrder,
      <SuroyBook1EndgameCourt>[
        SuroyBook1EndgameCourt.davao,
        SuroyBook1EndgameCourt.biringan,
        SuroyBook1EndgameCourt.siquijor,
      ],
    );
    expect(
      SuroyBook1EndgameSiegeContract.bosses[SuroyBook1EndgameCourt.davao],
      SuroyBook1EndgameBoss.tiyanak,
    );
    expect(
      SuroyBook1EndgameSiegeContract.bosses[SuroyBook1EndgameCourt.biringan],
      SuroyBook1EndgameBoss.manananggal,
    );
    expect(
      SuroyBook1EndgameSiegeContract.bosses[SuroyBook1EndgameCourt.siquijor],
      SuroyBook1EndgameBoss.sirena,
    );
  });
}
