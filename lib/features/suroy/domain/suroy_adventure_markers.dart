import 'suroy_exploration_state.dart';
import 'suroy_fog_of_war.dart';
import 'suroy_hex_access.dart';

enum SuroyAdventureMarkerKind {
  encounter,
  landmark,
  checkpoint,
  story,
}

class SuroyAdventureMarker {
  const SuroyAdventureMarker({
    required this.id,
    required this.mapId,
    required this.hex,
    required this.kind,
    required this.label,
    this.requiredStoryFlags = const <String>{},
    this.grantedStoryFlags = const <String>{},
    this.encounterId,
    this.checkpointId,
    this.nextStoryNodeId,
    this.landmarkText,
  });

  final String id;
  final String mapId;
  final int hex;
  final SuroyAdventureMarkerKind kind;
  final String label;
  final Set<String> requiredStoryFlags;
  final Set<String> grantedStoryFlags;
  final String? encounterId;
  final String? checkpointId;
  final String? nextStoryNodeId;
  final String? landmarkText;

  bool storyEnabled(Set<String> flags) =>
      flags.containsAll(requiredStoryFlags);
}

class SuroyAdventureMarkerProjection {
  const SuroyAdventureMarkerProjection({
    required this.marker,
    required this.visible,
  });

  final SuroyAdventureMarker marker;
  final bool visible;
}

class SuroyAdventureMarkerProjector {
  const SuroyAdventureMarkerProjector();

  SuroyAdventureMarkerProjection project({
    required SuroyAdventureMarker marker,
    required SuroyMapExplorationState exploration,
    required SuroyHexAccessProfile accessProfile,
    required Set<String> storyFlags,
    required Set<int> visibleNow,
  }) {
    if (!marker.storyEnabled(storyFlags)) {
      return SuroyAdventureMarkerProjection(
        marker: marker,
        visible: false,
      );
    }

    final fog = const SuroyFogOfWarProjector().project(
      hex: marker.hex,
      exploration: exploration,
      accessProfile: accessProfile,
      storyFlags: storyFlags,
      visibleNow: visibleNow,
      hasHiddenMarker: true,
    );

    return SuroyAdventureMarkerProjection(
      marker: marker,
      visible: fog.markerVisible,
    );
  }
}

class SuroyBook1MarkerCatalog {
  const SuroyBook1MarkerCatalog._();

  static const markers = <SuroyAdventureMarker>[
    SuroyAdventureMarker(
      id: 'siquijor_balete',
      mapId: 'siquijor',
      hex: 7,
      kind: SuroyAdventureMarkerKind.landmark,
      label: 'BALETE',
      landmarkText: 'An old balete watches over the path.',
      grantedStoryFlags: <String>{'book1.landmark.siquijor_balete_seen'},
    ),
    SuroyAdventureMarker(
      id: 'siquijor_trail_checkpoint',
      mapId: 'siquijor',
      hex: 10,
      kind: SuroyAdventureMarkerKind.checkpoint,
      label: 'CHECKPOINT',
      checkpointId: 'siquijor_trail_10',
    ),
    SuroyAdventureMarker(
      id: 'siquijor_kaptan_gate',
      mapId: 'siquijor',
      hex: 19,
      kind: SuroyAdventureMarkerKind.story,
      label: 'KAPTAN',
      requiredStoryFlags: <String>{
        SuroyBook1StoryGates.kaptanEndgame,
      },
      nextStoryNodeId: 'kaptan_endgame_gate_reached',
    ),
    SuroyAdventureMarker(
      id: 'davao_gaba_encounter',
      mapId: 'davao',
      hex: 12,
      kind: SuroyAdventureMarkerKind.encounter,
      label: 'GABA',
      encounterId: 'davao_gaba_encounter',
      grantedStoryFlags: <String>{'book1.encounter.davao_gaba_cleared'},
    ),
    SuroyAdventureMarker(
      id: 'biringan_hidden_gate',
      mapId: 'biringan',
      hex: 14,
      kind: SuroyAdventureMarkerKind.landmark,
      label: 'HIDDEN GATE',
      landmarkText: 'A hidden gate flickers at the edge of Biringan.',
      grantedStoryFlags: <String>{'book1.landmark.biringan_hidden_gate_seen'},
    ),
  ];

  static List<SuroyAdventureMarker> forMap(String mapId) =>
      markers.where((marker) => marker.mapId == mapId).toList(growable: false);
}
