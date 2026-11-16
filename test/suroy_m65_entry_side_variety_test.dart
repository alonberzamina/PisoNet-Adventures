import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_entry_side.dart';

void main() {
  test('M65 adjacent Replay seeds can approach from opposite Court edges', () {
    const runtime = SuroyReplayEntrySideRuntime();
    final a = runtime.resolve(scenarioId: 'replay.test', seed: 10);
    final b = runtime.resolve(scenarioId: 'replay.test', seed: 11);
    expect(a.side, isNot(b.side));
  });
}
