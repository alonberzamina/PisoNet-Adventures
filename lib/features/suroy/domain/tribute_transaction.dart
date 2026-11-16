import 'suroy_campaign_state.dart';
import 'suroy_encounter_state.dart';
import 'suroy_manifestation.dart';
import 'tribute_summon.dart';

enum TributeTransactionStage {
  locked,
  transitioning,
  committed,
  aborted,
}

/// Immutable record of one in-progress Tribute Summon transaction.
///
/// The transaction deliberately records the participants and their original
/// lifecycle states before any transition begins. This makes pre-commit abort
/// deterministic and keeps Tribute separate from defeat/death semantics.
class TributeTransaction {
  TributeTransaction({
    required this.definitionId,
    required this.encounterId,
    required this.resultIdentity,
    required List<String> participantInstanceIds,
    required Map<String, SuroyManifestationState> originalStates,
    required this.sourcePhase,
    required this.stage,
  })  : participantInstanceIds =
            List<String>.unmodifiable(participantInstanceIds),
        originalStates = Map<String, SuroyManifestationState>.unmodifiable(
          originalStates,
        );

  final String definitionId;
  final String encounterId;
  final SuroyBeingIdentity resultIdentity;
  final List<String> participantInstanceIds;
  final Map<String, SuroyManifestationState> originalStates;
  final SuroyEncounterPhase sourcePhase;
  final TributeTransactionStage stage;

  TributeTransaction copyWith({TributeTransactionStage? stage}) {
    return TributeTransaction(
      definitionId: definitionId,
      encounterId: encounterId,
      resultIdentity: resultIdentity,
      participantInstanceIds: participantInstanceIds,
      originalStates: originalStates,
      sourcePhase: sourcePhase,
      stage: stage ?? this.stage,
    );
  }
}

class TributeTransactionFailure {
  const TributeTransactionFailure({
    required this.code,
    required this.message,
    this.requirementId,
    this.instanceId,
  });

  final String code;
  final String message;
  final String? requirementId;
  final String? instanceId;
}

/// Return value for every transaction operation.
///
/// On failure, [encounter] is always the same encounter state supplied to the
/// operation. No partial manifestation transition is returned.
class TributeTransactionOutcome {
  TributeTransactionOutcome({
    required this.encounter,
    required List<TributeTransactionFailure> failures,
    this.transaction,
  }) : failures = List<TributeTransactionFailure>.unmodifiable(failures);

  final SuroyEncounterState encounter;
  final TributeTransaction? transaction;
  final List<TributeTransactionFailure> failures;

  bool get succeeded => failures.isEmpty;
}

/// Executes the domain-only lifecycle of a Tribute Summon.
///
/// M2 stops after the tribute is committed. It never inserts or animates the
/// legendary result Being; a successful commit advances the encounter only to
/// [SuroyEncounterPhase.legendaryManifestation].
class TributeTransactionService {
  const TributeTransactionService({
    this.evaluator = const TributeSummonEvaluator(),
  });

  final TributeSummonEvaluator evaluator;

  /// Validates and locks the exact manifestations that will become tribute.
  ///
  /// The selected subset is evaluated as the Tribute's manifestation pool.
  /// This prevents an unrelated active Being from satisfying count, type, or
  /// manifestation-affinity requirements on behalf of the selected tribute.
  TributeTransactionOutcome prepare({
    required TributeSummonDefinition definition,
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
    required Iterable<String> participantInstanceIds,
  }) {
    final requestedIds = participantInstanceIds.toList(growable: false);
    final failures = <TributeTransactionFailure>[];

    if (requestedIds.isEmpty) {
      failures.add(
        const TributeTransactionFailure(
          code: 'no_participants',
          message: 'A Tribute transaction requires at least one participant.',
        ),
      );
      return TributeTransactionOutcome(
        encounter: encounter,
        failures: failures,
      );
    }

    if (requestedIds.toSet().length != requestedIds.length) {
      failures.add(
        const TributeTransactionFailure(
          code: 'duplicate_participant',
          message: 'Tribute participant instance IDs must be unique.',
        ),
      );
      return TributeTransactionOutcome(
        encounter: encounter,
        failures: failures,
      );
    }

    final byId = <String, SuroyManifestation>{
      for (final manifestation in encounter.manifestations)
        manifestation.instanceId: manifestation,
    };

    for (final instanceId in requestedIds) {
      final manifestation = byId[instanceId];
      if (manifestation == null) {
        failures.add(
          TributeTransactionFailure(
            code: 'unknown_participant',
            message: 'Unknown Tribute participant: $instanceId.',
            instanceId: instanceId,
          ),
        );
      } else if (!manifestation.isActiveManifestation) {
        failures.add(
          TributeTransactionFailure(
            code: 'inactive_participant',
            message: 'Tribute participant is not actively manifested: $instanceId.',
            instanceId: instanceId,
          ),
        );
      }
    }

    if (failures.isNotEmpty) {
      return TributeTransactionOutcome(
        encounter: encounter,
        failures: failures,
      );
    }

    final requestedSet = requestedIds.toSet();
    final selected = encounter.manifestations
        .where((manifestation) => requestedSet.contains(manifestation.instanceId))
        .toList(growable: false);

    final selectionProbe = encounter.copyWith(manifestations: selected);
    final eligibility = evaluator.evaluate(
      definition: definition,
      campaign: campaign,
      encounter: selectionProbe,
    );

    if (!eligibility.eligible) {
      return TributeTransactionOutcome(
        encounter: encounter,
        failures: eligibility.failures
            .map(
              (failure) => TributeTransactionFailure(
                code: 'eligibility_${failure.code}',
                message: failure.message,
                requirementId: failure.requirementId,
              ),
            )
            .toList(growable: false),
      );
    }

    final originalStates = <String, SuroyManifestationState>{
      for (final manifestation in selected)
        manifestation.instanceId: manifestation.state,
    };

    final transaction = TributeTransaction(
      definitionId: definition.id,
      encounterId: encounter.encounterId,
      resultIdentity: definition.resultIdentity,
      participantInstanceIds:
          selected.map((manifestation) => manifestation.instanceId).toList(),
      originalStates: originalStates,
      sourcePhase: encounter.phase,
      stage: TributeTransactionStage.locked,
    );

    return TributeTransactionOutcome(
      encounter: encounter,
      transaction: transaction,
      failures: const <TributeTransactionFailure>[],
    );
  }

  /// Starts the visible/story transition by moving only locked participants to
  /// [SuroyManifestationState.becomingTribute].
  TributeTransactionOutcome startTransition({
    required TributeTransaction transaction,
    required SuroyEncounterState encounter,
  }) {
    final failures = _validateTransactionContext(
      transaction: transaction,
      encounter: encounter,
      requiredStage: TributeTransactionStage.locked,
    );

    if (encounter.phase != transaction.sourcePhase) {
      failures.add(
        const TributeTransactionFailure(
          code: 'source_phase_changed',
          message: 'Encounter phase changed after Tribute participants were locked.',
        ),
      );
    }

    final byId = <String, SuroyManifestation>{
      for (final manifestation in encounter.manifestations)
        manifestation.instanceId: manifestation,
    };
    for (final instanceId in transaction.participantInstanceIds) {
      final manifestation = byId[instanceId];
      final originalState = transaction.originalStates[instanceId];
      if (manifestation == null || originalState == null) {
        failures.add(
          TributeTransactionFailure(
            code: 'participant_missing',
            message: 'Locked Tribute participant is missing: $instanceId.',
            instanceId: instanceId,
          ),
        );
      } else if (manifestation.state != originalState ||
          !manifestation.isActiveManifestation) {
        failures.add(
          TributeTransactionFailure(
            code: 'participant_state_changed',
            message: 'Locked Tribute participant changed state: $instanceId.',
            instanceId: instanceId,
          ),
        );
      }
    }

    if (failures.isNotEmpty) {
      return TributeTransactionOutcome(
        encounter: encounter,
        transaction: transaction,
        failures: failures,
      );
    }

    final selected = transaction.participantInstanceIds.toSet();
    final transitioned = encounter.manifestations
        .map(
          (manifestation) => selected.contains(manifestation.instanceId)
              ? manifestation.copyWith(
                  state: SuroyManifestationState.becomingTribute,
                )
              : manifestation,
        )
        .toList(growable: false);

    return TributeTransactionOutcome(
      encounter: encounter.copyWith(
        phase: SuroyEncounterPhase.tributeTransition,
        manifestations: transitioned,
      ),
      transaction: transaction.copyWith(
        stage: TributeTransactionStage.transitioning,
      ),
      failures: const <TributeTransactionFailure>[],
    );
  }

  /// Commits the Tribute. Participants return to the Core and leave the Court.
  ///
  /// This is intentionally not a defeat transition. No legendary result Being
  /// is created here; presentation/manifestation is a later milestone.
  TributeTransactionOutcome commit({
    required TributeTransaction transaction,
    required SuroyEncounterState encounter,
  }) {
    final failures = _validateTransactionContext(
      transaction: transaction,
      encounter: encounter,
      requiredStage: TributeTransactionStage.transitioning,
    );

    if (encounter.phase != SuroyEncounterPhase.tributeTransition) {
      failures.add(
        const TributeTransactionFailure(
          code: 'not_in_tribute_transition',
          message: 'Encounter is not in the Tribute transition phase.',
        ),
      );
    }

    final byId = <String, SuroyManifestation>{
      for (final manifestation in encounter.manifestations)
        manifestation.instanceId: manifestation,
    };
    for (final instanceId in transaction.participantInstanceIds) {
      final manifestation = byId[instanceId];
      if (manifestation == null) {
        failures.add(
          TributeTransactionFailure(
            code: 'participant_missing',
            message: 'Transitioning Tribute participant is missing: $instanceId.',
            instanceId: instanceId,
          ),
        );
      } else if (manifestation.state !=
          SuroyManifestationState.becomingTribute) {
        failures.add(
          TributeTransactionFailure(
            code: 'participant_not_transitioning',
            message: 'Tribute participant is not becoming tribute: $instanceId.',
            instanceId: instanceId,
          ),
        );
      }
    }

    if (failures.isNotEmpty) {
      return TributeTransactionOutcome(
        encounter: encounter,
        transaction: transaction,
        failures: failures,
      );
    }

    final selected = transaction.participantInstanceIds.toSet();
    final committedManifestations = encounter.manifestations
        .map(
          (manifestation) => selected.contains(manifestation.instanceId)
              ? manifestation.copyWith(
                  state: SuroyManifestationState.returnedToCore,
                  clearCurrentHex: true,
                )
              : manifestation,
        )
        .toList(growable: false);

    return TributeTransactionOutcome(
      encounter: encounter.copyWith(
        phase: SuroyEncounterPhase.legendaryManifestation,
        manifestations: committedManifestations,
      ),
      transaction: transaction.copyWith(
        stage: TributeTransactionStage.committed,
      ),
      failures: const <TributeTransactionFailure>[],
    );
  }

  /// Cancels a locked transaction or rolls back a transition before commit.
  /// A committed transaction cannot be undone in-place; replay/reset must use
  /// the encounter seed/checkpoint to restore the prototype cleanly.
  TributeTransactionOutcome abort({
    required TributeTransaction transaction,
    required SuroyEncounterState encounter,
  }) {
    final failures = _validateTransactionIdentity(
      transaction: transaction,
      encounter: encounter,
    );

    if (transaction.stage == TributeTransactionStage.committed) {
      failures.add(
        const TributeTransactionFailure(
          code: 'already_committed',
          message: 'A committed Tribute must be restored through replay/reset.',
        ),
      );
    } else if (transaction.stage == TributeTransactionStage.aborted) {
      failures.add(
        const TributeTransactionFailure(
          code: 'already_aborted',
          message: 'Tribute transaction is already aborted.',
        ),
      );
    }

    if (failures.isNotEmpty) {
      return TributeTransactionOutcome(
        encounter: encounter,
        transaction: transaction,
        failures: failures,
      );
    }

    if (transaction.stage == TributeTransactionStage.locked) {
      return TributeTransactionOutcome(
        encounter: encounter,
        transaction: transaction.copyWith(stage: TributeTransactionStage.aborted),
        failures: const <TributeTransactionFailure>[],
      );
    }

    final selected = transaction.participantInstanceIds.toSet();
    final byId = <String, SuroyManifestation>{
      for (final manifestation in encounter.manifestations)
        manifestation.instanceId: manifestation,
    };
    for (final instanceId in selected) {
      final manifestation = byId[instanceId];
      if (manifestation == null) {
        failures.add(
          TributeTransactionFailure(
            code: 'participant_missing',
            message: 'Transitioning Tribute participant is missing: $instanceId.',
            instanceId: instanceId,
          ),
        );
      } else if (manifestation.state !=
          SuroyManifestationState.becomingTribute) {
        failures.add(
          TributeTransactionFailure(
            code: 'participant_state_changed',
            message: 'Cannot safely restore changed participant: $instanceId.',
            instanceId: instanceId,
          ),
        );
      }
    }

    if (failures.isNotEmpty) {
      return TributeTransactionOutcome(
        encounter: encounter,
        transaction: transaction,
        failures: failures,
      );
    }

    final restored = encounter.manifestations
        .map((manifestation) {
          final originalState = transaction.originalStates[manifestation.instanceId];
          if (originalState == null) return manifestation;
          return manifestation.copyWith(state: originalState);
        })
        .toList(growable: false);

    return TributeTransactionOutcome(
      encounter: encounter.copyWith(
        phase: transaction.sourcePhase,
        manifestations: restored,
      ),
      transaction: transaction.copyWith(stage: TributeTransactionStage.aborted),
      failures: const <TributeTransactionFailure>[],
    );
  }

  List<TributeTransactionFailure> _validateTransactionContext({
    required TributeTransaction transaction,
    required SuroyEncounterState encounter,
    required TributeTransactionStage requiredStage,
  }) {
    final failures = _validateTransactionIdentity(
      transaction: transaction,
      encounter: encounter,
    );
    if (transaction.stage != requiredStage) {
      failures.add(
        TributeTransactionFailure(
          code: 'invalid_stage',
          message:
              'Tribute transaction stage must be ${requiredStage.name}; found ${transaction.stage.name}.',
        ),
      );
    }
    return failures;
  }

  List<TributeTransactionFailure> _validateTransactionIdentity({
    required TributeTransaction transaction,
    required SuroyEncounterState encounter,
  }) {
    if (transaction.encounterId == encounter.encounterId) {
      return <TributeTransactionFailure>[];
    }
    return <TributeTransactionFailure>[
      const TributeTransactionFailure(
        code: 'encounter_mismatch',
        message: 'Tribute transaction belongs to a different encounter.',
      ),
    ];
  }
}
