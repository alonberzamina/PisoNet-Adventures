import 'suroy_encounter_state.dart';
import 'suroy_manifestation.dart';
import 'tribute_transaction.dart';

enum LegendaryManifestationStage {
  ready,
  coinAwakening,
  manifestationForming,
  identityReveal,
  complete,
}

enum LegendaryPresentationCue {
  lockEncounterInput,
  focusSource,
  activateLegendaryCoin,
  gatherTributeLight,
  eruptLegendaryLight,
  formManifestation,
  revealIdentity,
  releaseEncounterInput,
}

class LegendaryManifestationDefinition {
  LegendaryManifestationDefinition({
    required this.id,
    required this.resultIdentity,
    required this.sourceItemId,
    required this.manifestationInstanceId,
    required List<LegendaryPresentationCue> presentationCues,
  }) : presentationCues =
            List<LegendaryPresentationCue>.unmodifiable(presentationCues);

  final String id;
  final SuroyBeingIdentity resultIdentity;
  final String sourceItemId;
  final String manifestationInstanceId;
  final List<LegendaryPresentationCue> presentationCues;
}

class LegendaryManifestationSession {
  const LegendaryManifestationSession({
    required this.definitionId,
    required this.encounterId,
    required this.resultIdentity,
    required this.sourceItemId,
    required this.manifestationInstanceId,
    required this.stage,
    required this.cueIndex,
  });

  final String definitionId;
  final String encounterId;
  final SuroyBeingIdentity resultIdentity;
  final String sourceItemId;
  final String manifestationInstanceId;
  final LegendaryManifestationStage stage;
  final int cueIndex;

  LegendaryManifestationSession copyWith({
    LegendaryManifestationStage? stage,
    int? cueIndex,
  }) {
    return LegendaryManifestationSession(
      definitionId: definitionId,
      encounterId: encounterId,
      resultIdentity: resultIdentity,
      sourceItemId: sourceItemId,
      manifestationInstanceId: manifestationInstanceId,
      stage: stage ?? this.stage,
      cueIndex: cueIndex ?? this.cueIndex,
    );
  }
}

class LegendaryManifestationFailure {
  const LegendaryManifestationFailure({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;
}

class LegendaryManifestationOutcome {
  LegendaryManifestationOutcome({
    required this.encounter,
    required List<LegendaryManifestationFailure> failures,
    this.session,
    this.cue,
  }) : failures =
            List<LegendaryManifestationFailure>.unmodifiable(failures);

  final SuroyEncounterState encounter;
  final LegendaryManifestationSession? session;
  final LegendaryPresentationCue? cue;
  final List<LegendaryManifestationFailure> failures;

  bool get succeeded => failures.isEmpty;
}

/// Domain coordinator for a legendary manifestation presentation.
///
/// This service owns no timers, widgets, audio, camera, or animation runtime.
/// It exposes deterministic presentation cues for a future Court presenter.
class LegendaryManifestationService {
  const LegendaryManifestationService();

  LegendaryManifestationOutcome begin({
    required LegendaryManifestationDefinition definition,
    required TributeTransaction tribute,
    required SuroyEncounterState encounter,
  }) {
    final failures = <LegendaryManifestationFailure>[];

    if (tribute.encounterId != encounter.encounterId) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'encounter_mismatch',
          message: 'Tribute belongs to a different encounter.',
        ),
      );
    }
    if (tribute.stage != TributeTransactionStage.committed) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'tribute_not_committed',
          message: 'Legendary manifestation requires a committed Tribute.',
        ),
      );
    }
    if (encounter.phase != SuroyEncounterPhase.legendaryManifestation) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'wrong_encounter_phase',
          message: 'Encounter is not ready for legendary manifestation.',
        ),
      );
    }
    if (!_sameIdentity(tribute.resultIdentity, definition.resultIdentity)) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'result_identity_mismatch',
          message: 'Tribute result does not match the legendary definition.',
        ),
      );
    }
    if (definition.presentationCues.isEmpty) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'empty_presentation',
          message: 'Legendary manifestation requires presentation cues.',
        ),
      );
    }
    if (encounter.manifestations.any(
      (manifestation) =>
          manifestation.instanceId == definition.manifestationInstanceId,
    )) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'duplicate_manifestation_instance',
          message: 'Legendary manifestation instance already exists.',
        ),
      );
    }

    if (failures.isNotEmpty) {
      return LegendaryManifestationOutcome(
        encounter: encounter,
        failures: failures,
      );
    }

    final session = LegendaryManifestationSession(
      definitionId: definition.id,
      encounterId: encounter.encounterId,
      resultIdentity: definition.resultIdentity,
      sourceItemId: definition.sourceItemId,
      manifestationInstanceId: definition.manifestationInstanceId,
      stage: _stageForCue(definition.presentationCues.first),
      cueIndex: 0,
    );

    return LegendaryManifestationOutcome(
      encounter: encounter,
      session: session,
      cue: definition.presentationCues.first,
      failures: const <LegendaryManifestationFailure>[],
    );
  }

  LegendaryManifestationOutcome advance({
    required LegendaryManifestationDefinition definition,
    required LegendaryManifestationSession session,
    required SuroyEncounterState encounter,
  }) {
    final failures = _validateSession(
      definition: definition,
      session: session,
      encounter: encounter,
    );
    if (session.stage == LegendaryManifestationStage.complete) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'already_complete',
          message: 'Legendary manifestation is already complete.',
        ),
      );
    }
    if (failures.isNotEmpty) {
      return LegendaryManifestationOutcome(
        encounter: encounter,
        session: session,
        failures: failures,
      );
    }

    final nextIndex = session.cueIndex + 1;
    if (nextIndex >= definition.presentationCues.length) {
      return _complete(
        definition: definition,
        session: session,
        encounter: encounter,
      );
    }

    final cue = definition.presentationCues[nextIndex];
    return LegendaryManifestationOutcome(
      encounter: encounter,
      session: session.copyWith(
        cueIndex: nextIndex,
        stage: _stageForCue(cue),
      ),
      cue: cue,
      failures: const <LegendaryManifestationFailure>[],
    );
  }

  LegendaryManifestationOutcome _complete({
    required LegendaryManifestationDefinition definition,
    required LegendaryManifestationSession session,
    required SuroyEncounterState encounter,
  }) {
    final kaptan = SuroyManifestation(
      instanceId: definition.manifestationInstanceId,
      identity: definition.resultIdentity,
      state: SuroyManifestationState.manifested,
      sourceCoinId: definition.sourceItemId,
    );

    final manifestations = <SuroyManifestation>[
      ...encounter.manifestations,
      kaptan,
    ];

    return LegendaryManifestationOutcome(
      encounter: encounter.copyWith(
        phase: SuroyEncounterPhase.climax,
        manifestations: manifestations,
      ),
      session: session.copyWith(
        stage: LegendaryManifestationStage.complete,
        cueIndex: definition.presentationCues.length,
      ),
      failures: const <LegendaryManifestationFailure>[],
    );
  }

  List<LegendaryManifestationFailure> _validateSession({
    required LegendaryManifestationDefinition definition,
    required LegendaryManifestationSession session,
    required SuroyEncounterState encounter,
  }) {
    final failures = <LegendaryManifestationFailure>[];
    if (session.definitionId != definition.id) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'definition_mismatch',
          message: 'Manifestation session uses a different definition.',
        ),
      );
    }
    if (session.encounterId != encounter.encounterId) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'encounter_mismatch',
          message: 'Manifestation session belongs to another encounter.',
        ),
      );
    }
    if (encounter.phase != SuroyEncounterPhase.legendaryManifestation) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'wrong_encounter_phase',
          message: 'Encounter left the legendary manifestation phase.',
        ),
      );
    }
    if (!_sameIdentity(session.resultIdentity, definition.resultIdentity)) {
      failures.add(
        const LegendaryManifestationFailure(
          code: 'result_identity_mismatch',
          message: 'Manifestation session result identity changed.',
        ),
      );
    }
    return failures;
  }

  static LegendaryManifestationStage _stageForCue(
    LegendaryPresentationCue cue,
  ) {
    switch (cue) {
      case LegendaryPresentationCue.lockEncounterInput:
      case LegendaryPresentationCue.focusSource:
        return LegendaryManifestationStage.ready;
      case LegendaryPresentationCue.activateLegendaryCoin:
      case LegendaryPresentationCue.gatherTributeLight:
        return LegendaryManifestationStage.coinAwakening;
      case LegendaryPresentationCue.eruptLegendaryLight:
      case LegendaryPresentationCue.formManifestation:
        return LegendaryManifestationStage.manifestationForming;
      case LegendaryPresentationCue.revealIdentity:
      case LegendaryPresentationCue.releaseEncounterInput:
        return LegendaryManifestationStage.identityReveal;
    }
  }

  static bool _sameIdentity(
    SuroyBeingIdentity left,
    SuroyBeingIdentity right,
  ) {
    return left.beingId == right.beingId &&
        left.manifestationIdentityId == right.manifestationIdentityId &&
        left.gameplayIdentityId == right.gameplayIdentityId &&
        left.storyIdentityId == right.storyIdentityId;
  }
}
