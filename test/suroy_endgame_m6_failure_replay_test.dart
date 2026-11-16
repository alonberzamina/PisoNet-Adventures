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
  test('M6 failure records result but remains replayable from pre-Tribute checkpoint', () {
    final o = reachClimax();
    o.resolveClimaxEncounter(SuroyClimaxResultKind.failure);
    final committed = o.commitPostBattleStory();
    expect(committed.succeeded, isTrue);
    expect(o.state.campaign.endgameResult, 'leviathan_prevails');
    expect(o.state.campaign.storyFlags, contains('leviathan_prevails'));
    expect(o.state.campaign.activeCheckpointId, 'endgame_pre_tribute');
    expect(o.state.campaign.campaignCompleted, isFalse);
    expect(o.state.campaign.freeSuroyUnlocked, isFalse);
    expect(o.state.encounter.completed, isTrue);

    expect(o.replay().succeeded, isTrue);
    expect(o.state.campaign.endgameResult, isNull);
    expect(o.state.campaign.currentChapterId, 'chapter_18');
    expect(o.state.campaign.activeCheckpointId, 'endgame_pre_tribute');
    expect(o.state.encounter.phase.name, 'tributeAvailable');
    expect(o.state.encounter.manifestations.length, 3);
  });
}
