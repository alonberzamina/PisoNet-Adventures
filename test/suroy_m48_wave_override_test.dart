import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';

void main() {
  test('M48 chapter-specific wave count tuning preserves GABA identity and modifiers', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.duwende,
          count: 2,
          modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
        ),
      ],
    );
    const modifiers = SuroyEncounterCombatModifiers(
      nakaugatHealPerRound: 8,
      gabaDamagePercent: 100,
      waveEntryCountDelta: 1,
    );

    final adjusted = modifiers.applyToPressure(directive);

    expect(adjusted.entries.single.count, 3);
    expect(adjusted.entries.single.being, SuroyGabaBeingKind.duwende);
    expect(
      adjusted.entries.single.modifiers,
      contains(SuroyGabaModifier.frenzied),
    );
  });
}
