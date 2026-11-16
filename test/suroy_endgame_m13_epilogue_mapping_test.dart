import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_aftermath_presentation.dart';

void main() {
  test('M13 exposes Epilogue and Free Suroy completion state', () {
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
    final p = SuroyAftermathPresentation.fromState(
      campaign: campaign,
      encounter: encounter,
      gameplay: null,
    );
    expect(p.stage, SuroyAftermathVisualStage.epilogueReady);
  });
}
