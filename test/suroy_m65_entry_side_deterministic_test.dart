import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_entry_side.dart';

void main() {
  test('M65 Replay entry side is deterministic for scenario and seed', () {
    const runtime = SuroyReplayEntrySideRuntime();
    final a = runtime.resolve(scenarioId: 'replay.test', seed: 41);
    final b = runtime.resolve(scenarioId: 'replay.test', seed: 41);
    expect(a.side, b.side);
    expect(a.startHex, b.startHex);
  });
}
