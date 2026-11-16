import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';

void reachClimax(SuroyEndgamePrototypeOrchestrator orchestrator) {
  orchestrator.prepareTribute();
  orchestrator.startTributeTransition();
  orchestrator.commitTribute();
  orchestrator.beginLegendaryManifestation();
  while (orchestrator.state.legendarySession!.stage !=
      LegendaryManifestationStage.complete) {
    orchestrator.advanceLegendaryManifestation();
  }
}

void main() {
  test('M4 records a post-climax result in campaign and encounter state', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    reachClimax(orchestrator);

    final outcome = orchestrator.resolveClimax('leviathan_defeated');
    expect(outcome.succeeded, isTrue);
    expect(orchestrator.state.encounter.phase, SuroyEncounterPhase.resolved);
    expect(orchestrator.state.encounter.completed, isTrue);
    expect(orchestrator.state.encounter.result, 'leviathan_defeated');
    expect(orchestrator.state.campaign.endgameResult, 'leviathan_defeated');
    expect(orchestrator.state.campaign.storyFlags, contains('endgame_resolved'));
  });

  test('M4 cannot record climax result before KAPTAN is ready', () {
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final result = orchestrator.resolveClimax('leviathan_defeated');
    expect(result.succeeded, isFalse);
    expect(result.failure!.code, 'climax_not_ready');
    expect(orchestrator.state.campaign.endgameResult, isNull);
  });
}
