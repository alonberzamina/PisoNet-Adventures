import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_fog_of_war.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';

void main() {
  test('M18 discovered visible and accessible remain independent', () {
    const exploration = SuroyMapExplorationState(
      mapId: SuroyBook1MapIds.siquijor,
      discoveredHexes: <int>{5},
    );
    const profile = SuroyHexAccessProfile(
      id: 'story_node_a',
      mapId: SuroyBook1MapIds.siquijor,
      accessibleHexes: <int>{5, 6},
    );

    final projection = const SuroyFogOfWarProjector().project(
      hex: 5,
      exploration: exploration,
      accessProfile: profile,
      storyFlags: const <String>{},
      visibleNow: const <int>{},
      hasHiddenMarker: true,
    );

    expect(projection.discovered, isTrue);
    expect(projection.visibleNow, isFalse);
    expect(projection.accessible, isTrue);
    expect(projection.markerVisible, isTrue);
  });

  test('M18 undiscovered marker stays hidden behind fog', () {
    const exploration =
        SuroyMapExplorationState(mapId: SuroyBook1MapIds.davao);
    const profile = SuroyHexAccessProfile(
      id: 'davao_story',
      mapId: SuroyBook1MapIds.davao,
      accessibleHexes: <int>{9},
    );

    final projection = const SuroyFogOfWarProjector().project(
      hex: 9,
      exploration: exploration,
      accessProfile: profile,
      storyFlags: const <String>{},
      visibleNow: const <int>{},
      hasHiddenMarker: true,
    );

    expect(projection.fullyFogged, isTrue);
    expect(projection.markerVisible, isFalse);
  });
}
