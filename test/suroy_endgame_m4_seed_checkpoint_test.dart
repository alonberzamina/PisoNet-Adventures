import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';

void main() {
  test('M4 seed starts at the authoritative pre-Tribute checkpoint', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final state = orchestrator.state;

    expect(state.checkpointId, SuroyEndgamePrototypeIds.checkpointId);
    expect(state.campaign.activeCheckpointId, SuroyEndgamePrototypeIds.checkpointId);
    expect(state.campaign.endgameResult, isNull);
    expect(state.encounter.phase, SuroyEncounterPhase.tributeAvailable);
    expect(state.encounter.completed, isFalse);
    expect(state.encounter.manifestations.map((m) => m.beingId).toSet(),
        <String>{'aswang', 'tikbalang', 'duwende'});
    expect(
      state.encounter.manifestations.every(
        (m) => m.state == SuroyManifestationState.battleActive,
      ),
      isTrue,
    );
  });

  test('M4 initial KAPTAN Tribute is eligible', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    expect(orchestrator.tributeEligibility.eligible, isTrue);
  });
}
