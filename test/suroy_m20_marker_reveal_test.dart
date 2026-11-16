import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_adventure_markers.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';

void main() {
  test('M20 marker remains hidden until its hex is discovered or visible', () {
    const marker = SuroyAdventureMarker(
      id: 'encounter',
      mapId: 'siquijor',
      hex: 5,
      kind: SuroyAdventureMarkerKind.encounter,
      label: 'ENCOUNTER',
    );
    const exploration = SuroyMapExplorationState(mapId: 'siquijor');
    const profile = SuroyHexAccessProfile(
      id: 'profile',
      mapId: 'siquijor',
      accessibleHexes: <int>{5},
    );

    final hidden = const SuroyAdventureMarkerProjector().project(
      marker: marker,
      exploration: exploration,
      accessProfile: profile,
      storyFlags: const <String>{},
      visibleNow: const <int>{},
    );
    expect(hidden.visible, isFalse);

    final visible = const SuroyAdventureMarkerProjector().project(
      marker: marker,
      exploration: exploration,
      accessProfile: profile,
      storyFlags: const <String>{},
      visibleNow: const <int>{5},
    );
    expect(visible.visible, isTrue);
  });

  test('M20 story-gated marker stays hidden before required flag', () {
    const marker = SuroyAdventureMarker(
      id: 'kaptan',
      mapId: 'siquijor',
      hex: 19,
      kind: SuroyAdventureMarkerKind.story,
      label: 'KAPTAN',
      requiredStoryFlags: <String>{SuroyBook1StoryGates.kaptanEndgame},
    );
    const exploration = SuroyMapExplorationState(
      mapId: 'siquijor',
      discoveredHexes: <int>{19},
    );
    const profile = SuroyHexAccessProfile(
      id: 'profile',
      mapId: 'siquijor',
      accessibleHexes: <int>{19},
    );

    final projection = const SuroyAdventureMarkerProjector().project(
      marker: marker,
      exploration: exploration,
      accessProfile: profile,
      storyFlags: const <String>{},
      visibleNow: const <int>{19},
    );
    expect(projection.visible, isFalse);
  });
}
