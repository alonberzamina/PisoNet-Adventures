import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';

void main() {
  test('M18 discovery is persistent per reusable Book 1 map', () {
    const state = SuroyBook1ExplorationState();

    final siquijor = state
        .forMap(SuroyBook1MapIds.siquijor)
        .discover(const <int>[2, 3, 4]);

    final updated = state.updateMap(siquijor);

    expect(updated.forMap(SuroyBook1MapIds.siquijor).discoveredHexes,
        containsAll(<int>[2, 3, 4]));
    expect(updated.forMap(SuroyBook1MapIds.davao).discoveredHexes, isEmpty);
  });
}
