import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_aftermath_presentation.dart';

void main() {
  test('M13 maps Chapter 20 readiness to visible aftermath', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_20',
      currentStoryNodeId: 'chapter_20_aftermath',
      storyFlags: <String>{'chapter_20_ready'},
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
    expect(p.stage, SuroyAftermathVisualStage.chapter20Ready);
    expect(p.showKaptanFarewell, isTrue);
    expect(p.showLeviathan, isFalse);
  });
}
