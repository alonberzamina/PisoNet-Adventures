import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';

SuroyEndgamePrototypeOrchestrator reachClimax() {
  final o = SuroyEndgamePrototypeOrchestrator.create();
  expect(o.prepareTribute().succeeded, isTrue);
  expect(o.startTributeTransition().succeeded, isTrue);
  expect(o.commitTribute().succeeded, isTrue);
  expect(o.beginLegendaryManifestation().succeeded, isTrue);
  while (o.state.legendarySession!.stage != LegendaryManifestationStage.complete) {
    expect(o.advanceLegendaryManifestation().succeeded, isTrue);
  }
  expect(o.beginClimaxEncounter().succeeded, isTrue);
  return o;
}

void main() {
  test('M6 Chapter 20 completion unlocks Epilogue and Free Suroy', () {
    final o = reachClimax();
    o.resolveClimaxEncounter(SuroyClimaxResultKind.victory);
    o.commitPostBattleStory();
    final outcome = o.completeVictoryAftermath();
    expect(outcome.succeeded, isTrue);
    final c = o.state.campaign;
    expect(c.currentChapterId, 'epilogue');
    expect(c.currentStoryNodeId, 'epilogue_ready');
    expect(c.completedStoryNodeIds, containsAll(<String>['chapter_19_kaptan_climax', 'chapter_20_aftermath']));
    expect(c.storyFlags, containsAll(<String>['chapter_20_complete', 'epilogue_ready', 'campaign_complete', 'free_suroy_unlocked']));
    expect(c.storyFlags, isNot(contains('chapter_20_ready')));
    expect(c.campaignCompleted, isTrue);
    expect(c.epilogueReady, isTrue);
    expect(c.freeSuroyUnlocked, isTrue);
    expect(c.activeCheckpointId, isNull);
  });
}
