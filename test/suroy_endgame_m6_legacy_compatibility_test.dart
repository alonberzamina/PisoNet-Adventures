import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';

void main() {
  test('M6 preserves legacy M4 resolveClimax shortcut behavior', () {
    final o = SuroyEndgamePrototypeOrchestrator.create();
    o.prepareTribute();
    o.startTributeTransition();
    o.commitTribute();
    o.beginLegendaryManifestation();
    while (o.state.legendarySession!.stage != LegendaryManifestationStage.complete) {
      o.advanceLegendaryManifestation();
    }
    final legacy = o.resolveClimax('legacy_result');
    expect(legacy.succeeded, isTrue);
    expect(o.state.campaign.endgameResult, 'legacy_result');
    expect(o.state.encounter.completed, isTrue);
  });
}
