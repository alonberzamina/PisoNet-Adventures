import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';

void main() {
  test('M18 exploration save round-trips all three reusable maps', () {
    const state = SuroyBook1ExplorationState(
      maps: <String, SuroyMapExplorationState>{
        SuroyBook1MapIds.siquijor: SuroyMapExplorationState(
          mapId: SuroyBook1MapIds.siquijor,
          discoveredHexes: <int>{1, 2},
          currentHex: 2,
        ),
        SuroyBook1MapIds.davao: SuroyMapExplorationState(
          mapId: SuroyBook1MapIds.davao,
          discoveredHexes: <int>{7},
        ),
        SuroyBook1MapIds.biringan: SuroyMapExplorationState(
          mapId: SuroyBook1MapIds.biringan,
        ),
      },
    );

    const codec = SuroyExplorationCodec();
    final decoded = codec.decode(codec.encode(state));

    expect(decoded.forMap(SuroyBook1MapIds.siquijor).currentHex, 2);
    expect(decoded.forMap(SuroyBook1MapIds.davao).discoveredHexes, <int>{7});
    expect(decoded.forMap(SuroyBook1MapIds.biringan).discoveredHexes, isEmpty);
  });
}
