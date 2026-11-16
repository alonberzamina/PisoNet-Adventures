import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';

void main() {
  test('M73 Story fails on Kapre or trio defeat only before Bakunawa sequence', () {
    const contract = SuroyBook1EndgameSiegeContract();

    expect(
      contract.isStoryFailure(
        kapreDefeated: true,
        defeatedBeingKinds: const <String>{},
        authoredBakunawaSequenceActive: false,
      ),
      isTrue,
    );

    for (final kind in const <String>{'aswang', 'tikbalang', 'duwende'}) {
      expect(
        contract.isStoryFailure(
          kapreDefeated: false,
          defeatedBeingKinds: <String>{kind},
          authoredBakunawaSequenceActive: false,
        ),
        isTrue,
      );
    }

    expect(
      contract.isStoryFailure(
        kapreDefeated: true,
        defeatedBeingKinds: const <String>{'aswang', 'tikbalang', 'duwende'},
        authoredBakunawaSequenceActive: true,
      ),
      isFalse,
    );
  });
}
