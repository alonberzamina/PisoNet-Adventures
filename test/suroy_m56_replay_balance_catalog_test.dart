import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_balance.dart';

void main() {
  test('M56 replay threat profile scales composition without hidden HP rules', () {
    final easy =
        SuroyReplayBalanceCatalog.forDifficulty(SuroyEncounterDifficulty.easy);
    final normal =
        SuroyReplayBalanceCatalog.forDifficulty(SuroyEncounterDifficulty.normal);
    final hard =
        SuroyReplayBalanceCatalog.forDifficulty(SuroyEncounterDifficulty.hard);

    expect(easy.baseBudget, lessThan(normal.baseBudget));
    expect(normal.baseBudget, lessThan(hard.baseBudget));
    expect(easy.waveCount, 2);
    expect(normal.waveCount, 3);
    expect(hard.waveCount, 4);
  });
}
