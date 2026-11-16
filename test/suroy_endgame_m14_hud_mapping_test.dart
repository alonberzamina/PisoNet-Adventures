import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_aftermath_presentation.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_cinematic_contract.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_story_hud.dart';

void main() {
  test('M14 story HUD maps campaign completion to player-facing unlock copy', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'epilogue',
      currentStoryNodeId: 'epilogue_ready',
      campaignCompleted: true,
      epilogueReady: true,
      freeSuroyUnlocked: true,
    );
    const encounter = SuroyEncounterState(
      encounterId: 'endgame',
      courtId: 'court_endgame_prototype',
      locationId: 'siquijor',
      phase: SuroyEncounterPhase.resolved,
    );
    final orchestrator = SuroyEndgamePrototypeOrchestrator.create();
    final projection = const SuroyEndgameCourtBridge().project(
      state: orchestrator.state,
      tributeEligibility: orchestrator.tributeEligibility,
    );
    const aftermath = SuroyAftermathPresentation(
      stage: SuroyAftermathVisualStage.epilogueReady,
      title: 'EPILOGUE READY',
      caption: '',
      restoreCourtLight: true,
      showKaptanFarewell: false,
      showLeviathan: false,
    );

    final hud = SuroyStoryHudViewModel.fromState(
      campaign: campaign,
      encounter: encounter,
      projection: projection,
      cinematicStage: SuroyEndgameCinematicStage.idle,
      aftermath: aftermath,
    );

    expect(hud.title, 'THE JOURNEY CONTINUES');
    expect(hud.showFreeSuroyUnlocked, isTrue);
  });
}
