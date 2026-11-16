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
  test('M6 victory commit advances to Chapter 20 but does not unlock Free Suroy early', () {
    final o = reachClimax();
    expect(o.resolveClimaxEncounter(SuroyClimaxResultKind.victory).succeeded, isTrue);
    final outcome = o.commitPostBattleStory();
    expect(outcome.succeeded, isTrue);
    final c = o.state.campaign;
    expect(c.currentChapterId, 'chapter_20');
    expect(c.currentStoryNodeId, 'chapter_20_aftermath');
    expect(c.endgameResult, 'leviathan_defeated');
    expect(c.completedStoryNodeIds, contains('chapter_19_kaptan_climax'));
    expect(c.storyFlags, containsAll(<String>['leviathan_defeated', 'chapter_19_complete', 'chapter_20_ready', 'endgame_resolved']));
    expect(c.campaignCompleted, isFalse);
    expect(c.epilogueReady, isFalse);
    expect(c.freeSuroyUnlocked, isFalse);
  });
}
