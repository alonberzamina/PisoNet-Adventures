import '../court/domain/suroy_endgame_court_catalog.dart';
import '../court/domain/suroy_hex_rules.dart';
import '../domain/legendary_manifestation.dart';
import '../domain/suroy_encounter_state.dart';
import '../domain/suroy_endgame_prototype.dart';
import '../domain/suroy_manifestation.dart';
import '../domain/tribute_summon.dart';

/// Suroy-owned aliases for the endgame exact-hex Court.
abstract final class SuroyEndgameCourtIds {
  static const String prototypeDomainCourtId = 'court_endgame_prototype';
  static const String prototypeTemplateCourtId = 'siquijor_hex_15';
}

class SuroyCourtManifestationProjection {
  const SuroyCourtManifestationProjection({
    required this.instanceId,
    required this.beingId,
    required this.manifestationIdentityId,
    required this.state,
    required this.globalHex,
    required this.terrainAffinityNames,
  });

  final String instanceId;
  final String beingId;
  final String manifestationIdentityId;
  final SuroyManifestationState state;
  final int? globalHex;
  final Set<String> terrainAffinityNames;

  bool get isPlaced => globalHex != null;
}

class SuroyEndgameCourtProjection {
  SuroyEndgameCourtProjection({
    required this.domainCourtId,
    required this.court,
    required List<SuroyCourtManifestationProjection> manifestations,
    required this.tributeActionAvailable,
    required this.tributeTransitionActive,
    required this.legendaryPresentationActive,
    required this.legendaryCue,
    required this.inputLocked,
    required this.climaxReady,
    required this.postBattleReady,
    required this.resolved,
  }) : manifestations =
            List<SuroyCourtManifestationProjection>.unmodifiable(manifestations);

  final String domainCourtId;
  final SuroyEndgameCourtDefinition court;
  final List<SuroyCourtManifestationProjection> manifestations;
  final bool tributeActionAvailable;
  final bool tributeTransitionActive;
  final bool legendaryPresentationActive;
  final LegendaryPresentationCue? legendaryCue;
  final bool inputLocked;
  final bool climaxReady;
  final bool postBattleReady;
  final bool resolved;

  bool get usesExactHex => court.usesHexEngagement;
  String? get mapAsset => court.mapAsset;
  Iterable<SuroyCourtManifestationProjection> get placedManifestations =>
      manifestations.where((manifestation) => manifestation.isPlaced);
  Iterable<SuroyCourtManifestationProjection> get unplacedManifestations =>
      manifestations.where((manifestation) => !manifestation.isPlaced);
}

/// Stateless adapter from the Suroy endgame domain into Suroy Court-facing data.
/// No Dula Court, terrain, controller, or network code is imported.
class SuroyEndgameCourtBridge {
  const SuroyEndgameCourtBridge();

  SuroyEndgameCourtDefinition resolveCourt(String domainCourtId) {
    final resolvedId = domainCourtId == SuroyEndgameCourtIds.prototypeDomainCourtId
        ? SuroyEndgameCourtIds.prototypeTemplateCourtId
        : domainCourtId;

    for (final court in SuroyEndgameCourtCatalog.all) {
      if (court.id == resolvedId) return court;
    }
    throw StateError('Unknown Suroy Court id: $domainCourtId');
  }

  SuroyEndgameCourtProjection project({
    required SuroyEndgamePrototypeState state,
    required TributeEligibility tributeEligibility,
  }) {
    final encounter = state.encounter;
    final court = resolveCourt(encounter.courtId);
    if (!court.usesHexEngagement) {
      throw StateError('Suroy endgame prototype requires an exact-hex Court.');
    }

    final manifestations = encounter.manifestations
        .where(
          (manifestation) =>
              manifestation.state != SuroyManifestationState.returnedToCore &&
              manifestation.state != SuroyManifestationState.dismissed,
        )
        .map((manifestation) => _projectManifestation(court, manifestation))
        .toList(growable: false);
    final kaptanActive = encounter.manifestations.any(
      (manifestation) =>
          manifestation.beingId == 'kaptan' &&
          manifestation.isActiveManifestation,
    );
    final legendarySession = state.legendarySession;
    final legendaryActive =
        encounter.phase == SuroyEncounterPhase.legendaryManifestation &&
            legendarySession != null &&
            legendarySession.stage != LegendaryManifestationStage.complete;

    return SuroyEndgameCourtProjection(
      domainCourtId: encounter.courtId,
      court: court,
      manifestations: manifestations,
      tributeActionAvailable:
          encounter.phase == SuroyEncounterPhase.tributeAvailable &&
              state.tribute == null &&
              tributeEligibility.eligible,
      tributeTransitionActive:
          encounter.phase == SuroyEncounterPhase.tributeTransition,
      legendaryPresentationActive: legendaryActive,
      legendaryCue: legendaryActive ? state.currentLegendaryCue : null,
      inputLocked: legendaryActive &&
          state.currentLegendaryCue !=
              LegendaryPresentationCue.releaseEncounterInput,
      climaxReady:
          encounter.phase == SuroyEncounterPhase.climax && kaptanActive,
      postBattleReady: encounter.phase == SuroyEncounterPhase.postBattle,
      resolved: encounter.phase == SuroyEncounterPhase.resolved,
    );
  }

  SuroyCourtManifestationProjection _projectManifestation(
    SuroyEndgameCourtDefinition court,
    SuroyManifestation manifestation,
  ) {
    final hex = manifestation.currentHex;
    if (hex != null && !SuroyHexRules.isValidHex(hex)) {
      throw StateError(
        'Manifestation ${manifestation.instanceId} has invalid exact hex $hex.',
      );
    }
    final terrain = hex == null
        ? const <String>{}
        : court.affinitiesAt(hex);

    return SuroyCourtManifestationProjection(
      instanceId: manifestation.instanceId,
      beingId: manifestation.beingId,
      manifestationIdentityId: manifestation.identity.manifestationIdentityId,
      state: manifestation.state,
      globalHex: hex,
      terrainAffinityNames: terrain,
    );
  }
}
