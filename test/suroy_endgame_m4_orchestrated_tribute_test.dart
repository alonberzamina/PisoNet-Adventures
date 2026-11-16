import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

void main() {
  test('M4 orchestrates prepare transition and commit in order', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();

    expect(orchestrator.prepareTribute().succeeded, isTrue);
    expect(orchestrator.state.tribute!.stage, TributeTransactionStage.locked);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.tributeAvailable);

    expect(orchestrator.startTributeTransition().succeeded, isTrue);
    expect(orchestrator.state.tribute!.stage, TributeTransactionStage.transitioning);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.tributeTransition);
    expect(
      orchestrator.state.encounter.manifestations.every(
        (m) => m.state == SuroyManifestationState.becomingTribute,
      ),
      isTrue,
    );

    expect(orchestrator.commitTribute().succeeded, isTrue);
    expect(orchestrator.state.tribute!.stage, TributeTransactionStage.committed);
    expect(
      orchestrator.state.encounter.phase,
      SuroyEncounterPhase.legendaryManifestation,
    );
    expect(
      orchestrator.state.encounter.manifestations.every(
        (m) =>
            m.state == SuroyManifestationState.returnedToCore &&
            m.currentHex == null,
      ),
      isTrue,
    );
  });

  test('M4 rejects out-of-order Tribute operations without mutation', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final before = orchestrator.state.encounter;

    final commit = orchestrator.commitTribute();
    expect(commit.succeeded, isFalse);
    expect(commit.failure!.code, 'tribute_not_prepared');
    expect(orchestrator.state.encounter, same(before));
  });
}
