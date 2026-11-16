import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';

void main() {
  test('M18 Siquijor remains reusable while exact KAPTAN hexes are gated', () {
    final profile = SuroyBook1HexAccessRegistry.kaptanEndgameProfile(
      mapId: SuroyBook1MapIds.siquijor,
      accessibleHexes: const <int>{20, 21, 22},
    );

    expect(profile.canEnter(20, const <String>{}), isFalse);
    expect(
      profile.canEnter(
        20,
        const <String>{SuroyBook1StoryGates.kaptanEndgame},
      ),
      isTrue,
    );
  });
}
