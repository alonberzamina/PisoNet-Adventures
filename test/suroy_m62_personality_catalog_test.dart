import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart';

void main() {
  test('M62 every GABA kind has a distinct personality', () {
    final labels = <String>{
      for (final kind in SuroyGabaBeingKind.values)
        SuroyReplayGabaPersonalityCatalog.forBeing(kind).label,
    };
    expect(labels.length, SuroyGabaBeingKind.values.length);
  });
}
