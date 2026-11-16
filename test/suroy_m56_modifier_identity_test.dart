import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M56 Lost Key uses existing approved GABA modifier identities', () {
    final scenario = SuroyReplayScenarioCatalog.lostKey();
    final modifiers = <SuroyGabaModifier>{
      for (final wave in scenario.pressure.waves)
        for (final entry in wave.entries) ...entry.modifiers,
    };

    expect(modifiers, contains(SuroyGabaModifier.veiled));
    expect(modifiers, contains(SuroyGabaModifier.malicious));
    expect(modifiers, contains(SuroyGabaModifier.corrupting));
    expect(modifiers, contains(SuroyGabaModifier.anchored));
  });
}
