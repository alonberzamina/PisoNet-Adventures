import '../../../core/enums/affinity_type.dart';
import 'suroy_manifestation.dart';

enum SuroyEncounterPhase {
  setup,
  exploration,
  combat,
  tributeAvailable,
  tributeTransition,
  legendaryManifestation,
  climax,
  postBattle,
  resolved,
}

/// Ephemeral state for one Suroy encounter.
///
/// Persistent Story Mode progression belongs in SuroyCampaignState. Keeping
/// this separate makes replay/reset deterministic and avoids Dula snapshots.
class SuroyEncounterState {
  const SuroyEncounterState({
    required this.encounterId,
    required this.courtId,
    required this.locationId,
    this.phase = SuroyEncounterPhase.setup,
    this.manifestations = const <SuroyManifestation>[],
    this.activeLocationAffinities = const <AffinityType>{},
    this.localStoryFlags = const <String>{},
    this.availableItemIds = const <String>{},
    this.karma = 0,
    this.gaba = 0,
    this.completed = false,
    this.result,
  });

  final String encounterId;
  final String courtId;
  final String locationId;
  final SuroyEncounterPhase phase;
  final List<SuroyManifestation> manifestations;
  final Set<AffinityType> activeLocationAffinities;
  final Set<String> localStoryFlags;
  final Set<String> availableItemIds;
  final int karma;
  final int gaba;
  final bool completed;
  final String? result;

  Iterable<SuroyManifestation> get activeManifestations =>
      manifestations.where((manifestation) => manifestation.isActiveManifestation);

  SuroyEncounterState copyWith({
    SuroyEncounterPhase? phase,
    List<SuroyManifestation>? manifestations,
    Set<AffinityType>? activeLocationAffinities,
    Set<String>? localStoryFlags,
    Set<String>? availableItemIds,
    int? karma,
    int? gaba,
    bool? completed,
    String? result,
    bool clearResult = false,
  }) {
    return SuroyEncounterState(
      encounterId: encounterId,
      courtId: courtId,
      locationId: locationId,
      phase: phase ?? this.phase,
      manifestations: manifestations ?? this.manifestations,
      activeLocationAffinities:
          activeLocationAffinities ?? this.activeLocationAffinities,
      localStoryFlags: localStoryFlags ?? this.localStoryFlags,
      availableItemIds: availableItemIds ?? this.availableItemIds,
      karma: karma ?? this.karma,
      gaba: gaba ?? this.gaba,
      completed: completed ?? this.completed,
      result: clearResult ? null : (result ?? this.result),
    );
  }
}

/// Immutable reset seed. Every call to [create] returns a fresh list so an
/// encounter prototype can be restored without retaining mutated runtime data.
class SuroyEncounterSeed {
  const SuroyEncounterSeed({
    required this.encounterId,
    required this.courtId,
    required this.locationId,
    this.phase = SuroyEncounterPhase.setup,
    this.manifestations = const <SuroyManifestation>[],
    this.activeLocationAffinities = const <AffinityType>{},
    this.localStoryFlags = const <String>{},
    this.availableItemIds = const <String>{},
    this.karma = 0,
    this.gaba = 0,
  });

  final String encounterId;
  final String courtId;
  final String locationId;
  final SuroyEncounterPhase phase;
  final List<SuroyManifestation> manifestations;
  final Set<AffinityType> activeLocationAffinities;
  final Set<String> localStoryFlags;
  final Set<String> availableItemIds;
  final int karma;
  final int gaba;

  SuroyEncounterState create() => SuroyEncounterState(
        encounterId: encounterId,
        courtId: courtId,
        locationId: locationId,
        phase: phase,
        manifestations: List<SuroyManifestation>.of(manifestations),
        activeLocationAffinities: Set<AffinityType>.of(activeLocationAffinities),
        localStoryFlags: Set<String>.of(localStoryFlags),
        availableItemIds: Set<String>.of(availableItemIds),
        karma: karma,
        gaba: gaba,
      );
}
