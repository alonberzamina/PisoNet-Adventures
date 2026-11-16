import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_balance.dart';

void main() {
  test('M56 GABA threat cost is deterministic and composition-only', () {
    expect(SuroyReplayBalanceCatalog.threatCost(SuroyGabaBeingKind.duwende), 1);
    expect(SuroyReplayBalanceCatalog.threatCost(SuroyGabaBeingKind.kapre), 3);

    const entries = <SuroyGabaWaveEntry>[
      SuroyGabaWaveEntry(being: SuroyGabaBeingKind.aswang, count: 2),
      SuroyGabaWaveEntry(being: SuroyGabaBeingKind.tiyanak, count: 1),
    ];
    expect(SuroyReplayBalanceCatalog.waveThreatCost(entries), 5);
  });
}
