import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_sequence.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_bakunawa_story_panels.dart';

void main() {
  test('M26 binder maps boss reveal and victory correctly', () {
    const revealState = SuroyBakunawaBattleState(
      phase: SuroyBakunawaBattlePhase.partialEmergence,
      round: 1,
      kaptanGuard: 3,
      gabaAnchorsCleared: 0,
      exposedRoundsSurvived: 0,
      onFinalInvocationHex: false,
      holyRainCasts: 0,
      activeWave: 1,
    );
    final reveal = const SuroyBakunawaStoryPanelBinder().select(
      event: StoryPanelSemanticEvent.bossPhaseChanged,
      battle: revealState,
      anchorsCleared: 0,
    );
    expect(reveal?.id, SuroyBakunawaStoryPanelIds.firstBakunawaSign);

    const winState = SuroyBakunawaBattleState(
      phase: SuroyBakunawaBattlePhase.victory,
      round: 4,
      kaptanGuard: 2,
      gabaAnchorsCleared: 2,
      exposedRoundsSurvived: 2,
      onFinalInvocationHex: true,
      holyRainCasts: 2,
      activeWave: 0,
    );
    final win = const SuroyBakunawaStoryPanelBinder().select(
      event: StoryPanelSemanticEvent.victory,
      battle: winState,
      anchorsCleared: 2,
    );
    expect(win?.id, SuroyBakunawaStoryPanelIds.bakunawaDefeated);
  });
}
