import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 finding Lost Key assigns carrier and emits search-pressure wave', () {
    final runtime = const SuroyReplayRuntime();
    final run = runtime.beginLostKey(seed: 77);
    final keyHex = run.objectiveState.itemHexes['lost_key']!;

    final result = runtime.searchAtHex(
      session: run,
      hex: keyHex,
      carrierBeingId: 'player_aswang_1',
    );

    expect(result.session.hasKey, isTrue);
    expect(result.session.carrierBeingId, 'player_aswang_1');
    expect(
      result.session.pressureState.emittedWaveIds,
      contains('lost_key.search_pressure'),
    );
    expect(result.spawnedEnemyIds.length, 2);
  });
}
