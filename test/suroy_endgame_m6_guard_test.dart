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
  test('M6 blocks story commit before M5 postBattle exists', () {
    final o = SuroyEndgamePrototypeOrchestrator.create();
    final outcome = o.commitPostBattleStory();
    expect(outcome.succeeded, isFalse);
    expect(outcome.failure!.code, 'climax_result_missing');
  });

  test('M6 blocks campaign completion before victorious Chapter 20 aftermath', () {
    final o = reachClimax();
    o.resolveClimaxEncounter(SuroyClimaxResultKind.failure);
    o.commitPostBattleStory();
    final outcome = o.completeVictoryAftermath();
    expect(outcome.succeeded, isFalse);
    expect(outcome.failure!.code, 'victory_not_committed');
    expect(o.state.campaign.freeSuroyUnlocked, isFalse);
  });
}
