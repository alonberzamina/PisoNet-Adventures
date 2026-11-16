import 'kaptan_endgame_definition.dart';
import 'suroy_encounter_state.dart';
import 'suroy_manifestation.dart';

/// Separate combat/story identity for a participant in a Suroy climax.
///
/// This is intentionally not a Dula Being/combat profile. A later combat
/// adapter can map [gameplayIdentityId] onto the appropriate Suroy rules.
class SuroyClimaxActorIdentity {
  const SuroyClimaxActorIdentity({
    required this.id,
    required this.beingId,
    required this.gameplayIdentityId,
    required this.storyIdentityId,
  });

  final String id;
  final String beingId;
  final String gameplayIdentityId;
  final String storyIdentityId;
}

enum SuroyClimaxStage {
  ready,
  engaged,
  postBattle,
}

enum SuroyClimaxResultKind {
  victory,
  failure,
}

enum SuroyClimaxActorStatus {
  available,
  engaged,
  defeated,
  withdrawn,
}

class SuroyClimaxResult {
  const SuroyClimaxResult({
    required this.kind,
    required this.resultId,
  });

  final SuroyClimaxResultKind kind;
  final String resultId;
}

class SuroyClimaxEncounterDefinition {
  const SuroyClimaxEncounterDefinition({
    required this.id,
    required this.encounterId,
    required this.heroIdentity,
    required this.opponentIdentity,
    required this.heroManifestationInstanceId,
    required this.victoryResultId,
    required this.failureResultId,
  });

  final String id;
  final String encounterId;
  final SuroyClimaxActorIdentity heroIdentity;
  final SuroyClimaxActorIdentity opponentIdentity;
  final String heroManifestationInstanceId;
  final String victoryResultId;
  final String failureResultId;
}

class SuroyClimaxSession {
  const SuroyClimaxSession({
    required this.definitionId,
    required this.encounterId,
    required this.stage,
    required this.heroStatus,
    required this.opponentStatus,
    this.result,
  });

  final String definitionId;
  final String encounterId;
  final SuroyClimaxStage stage;
  final SuroyClimaxActorStatus heroStatus;
  final SuroyClimaxActorStatus opponentStatus;
  final SuroyClimaxResult? result;

  bool get heroCombatAvailable =>
      stage == SuroyClimaxStage.engaged &&
      heroStatus == SuroyClimaxActorStatus.engaged;

  SuroyClimaxSession copyWith({
    SuroyClimaxStage? stage,
    SuroyClimaxActorStatus? heroStatus,
    SuroyClimaxActorStatus? opponentStatus,
    SuroyClimaxResult? result,
  }) {
    return SuroyClimaxSession(
      definitionId: definitionId,
      encounterId: encounterId,
      stage: stage ?? this.stage,
      heroStatus: heroStatus ?? this.heroStatus,
      opponentStatus: opponentStatus ?? this.opponentStatus,
      result: result ?? this.result,
    );
  }
}

class SuroyClimaxFailure {
  const SuroyClimaxFailure({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

class SuroyClimaxOutcome {
  SuroyClimaxOutcome({
    required this.encounter,
    required List<SuroyClimaxFailure> failures,
    this.session,
  }) : failures = List<SuroyClimaxFailure>.unmodifiable(failures);

  final SuroyEncounterState encounter;
  final SuroyClimaxSession? session;
  final List<SuroyClimaxFailure> failures;

  bool get succeeded => failures.isEmpty;
}

/// Generic combat-facing contract for a Suroy climax.
///
/// It does not calculate damage, movement, AI, targeting, Court geometry, or
/// animation. Those systems can report a final victory/failure into [resolve]
/// while this service owns only the safe Story Mode phase/result transition.
class SuroyClimaxEncounterService {
  const SuroyClimaxEncounterService();

  SuroyClimaxOutcome begin({
    required SuroyClimaxEncounterDefinition definition,
    required SuroyEncounterState encounter,
  }) {
    final failures = <SuroyClimaxFailure>[];

    if (encounter.encounterId != definition.encounterId) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'encounter_mismatch',
          message: 'Climax definition belongs to a different encounter.',
        ),
      );
    }
    if (encounter.phase != SuroyEncounterPhase.climax) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'wrong_encounter_phase',
          message: 'Encounter must be in the climax phase.',
        ),
      );
    }
    if (encounter.completed) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'encounter_already_completed',
          message: 'A completed encounter cannot begin a climax session.',
        ),
      );
    }

    SuroyManifestation? hero;
    for (final manifestation in encounter.manifestations) {
      if (manifestation.instanceId == definition.heroManifestationInstanceId) {
        hero = manifestation;
        break;
      }
    }
    if (hero == null) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'hero_manifestation_missing',
          message: 'Required climax hero manifestation is missing.',
        ),
      );
    } else {
      if (hero.beingId != definition.heroIdentity.beingId ||
          hero.identity.gameplayIdentityId !=
              definition.heroIdentity.gameplayIdentityId ||
          hero.identity.storyIdentityId != definition.heroIdentity.storyIdentityId) {
        failures.add(
          const SuroyClimaxFailure(
            code: 'hero_identity_mismatch',
            message: 'Manifested hero does not match the climax definition.',
          ),
        );
      }
      if (!hero.isActiveManifestation) {
        failures.add(
          const SuroyClimaxFailure(
            code: 'hero_not_active',
            message: 'Required climax hero is not actively manifested.',
          ),
        );
      }
    }

    if (failures.isNotEmpty) {
      return SuroyClimaxOutcome(encounter: encounter, failures: failures);
    }

    return SuroyClimaxOutcome(
      encounter: encounter,
      session: SuroyClimaxSession(
        definitionId: definition.id,
        encounterId: encounter.encounterId,
        stage: SuroyClimaxStage.engaged,
        heroStatus: SuroyClimaxActorStatus.engaged,
        opponentStatus: SuroyClimaxActorStatus.engaged,
      ),
      failures: const <SuroyClimaxFailure>[],
    );
  }

  SuroyClimaxOutcome resolve({
    required SuroyClimaxEncounterDefinition definition,
    required SuroyClimaxSession session,
    required SuroyEncounterState encounter,
    required SuroyClimaxResultKind resultKind,
  }) {
    final failures = <SuroyClimaxFailure>[];

    if (session.definitionId != definition.id ||
        session.encounterId != encounter.encounterId ||
        encounter.encounterId != definition.encounterId) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'session_mismatch',
          message: 'Climax session does not match the definition/encounter.',
        ),
      );
    }
    if (encounter.phase != SuroyEncounterPhase.climax) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'wrong_encounter_phase',
          message: 'Only an active climax can be resolved.',
        ),
      );
    }
    if (session.stage != SuroyClimaxStage.engaged) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'climax_not_engaged',
          message: 'Climax session is not actively engaged.',
        ),
      );
    }
    if (!session.heroCombatAvailable) {
      failures.add(
        const SuroyClimaxFailure(
          code: 'hero_unavailable',
          message: 'Climax hero is not available for combat resolution.',
        ),
      );
    }

    if (failures.isNotEmpty) {
      return SuroyClimaxOutcome(
        encounter: encounter,
        session: session,
        failures: failures,
      );
    }

    final result = SuroyClimaxResult(
      kind: resultKind,
      resultId: resultKind == SuroyClimaxResultKind.victory
          ? definition.victoryResultId
          : definition.failureResultId,
    );

    final resolvedSession = session.copyWith(
      stage: SuroyClimaxStage.postBattle,
      heroStatus: resultKind == SuroyClimaxResultKind.victory
          ? SuroyClimaxActorStatus.engaged
          : SuroyClimaxActorStatus.withdrawn,
      opponentStatus: resultKind == SuroyClimaxResultKind.victory
          ? SuroyClimaxActorStatus.defeated
          : SuroyClimaxActorStatus.engaged,
      result: result,
    );

    return SuroyClimaxOutcome(
      encounter: encounter.copyWith(
        phase: SuroyEncounterPhase.postBattle,
        completed: false,
        result: result.resultId,
      ),
      session: resolvedSession,
      failures: const <SuroyClimaxFailure>[],
    );
  }
}

const kaptanLeviathanClimaxHeroIdentity = SuroyClimaxActorIdentity(
  id: 'kaptan_climax_actor',
  beingId: 'kaptan',
  gameplayIdentityId: 'kaptan_leviathan_climax_gameplay',
  storyIdentityId: 'story_kaptan',
);

const leviathanClimaxOpponentIdentity = SuroyClimaxActorIdentity(
  id: 'leviathan_climax_actor',
  beingId: 'leviathan',
  gameplayIdentityId: 'leviathan_suroy_climax_gameplay',
  storyIdentityId: 'story_leviathan',
);

const kaptanLeviathanClimaxDefinition = SuroyClimaxEncounterDefinition(
  id: 'kaptan_leviathan_climax',
  encounterId: 'leviathan_endgame',
  heroIdentity: kaptanLeviathanClimaxHeroIdentity,
  opponentIdentity: leviathanClimaxOpponentIdentity,
  heroManifestationInstanceId: 'kaptan_endgame_01',
  victoryResultId: 'leviathan_defeated',
  failureResultId: 'leviathan_prevails',
);

/// Compile-time identity bridge: KAPTAN's M5 combat-facing identity must stay
/// aligned with the separate M3 manifestation/gameplay/story identity.
bool get kaptanClimaxIdentityMatchesManifestation =>
    kaptanEndgameIdentity.beingId == kaptanLeviathanClimaxHeroIdentity.beingId &&
    kaptanEndgameIdentity.gameplayIdentityId ==
        kaptanLeviathanClimaxHeroIdentity.gameplayIdentityId &&
    kaptanEndgameIdentity.storyIdentityId ==
        kaptanLeviathanClimaxHeroIdentity.storyIdentityId;
