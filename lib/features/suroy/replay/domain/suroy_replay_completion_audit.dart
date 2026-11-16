import '../../objectives/domain/suroy_objective_definition.dart';
import 'suroy_replay_scenario.dart';

class SuroyReplayCompletionAuditResult {
  const SuroyReplayCompletionAuditResult({
    required this.scenarioId,
    required this.issues,
  });

  final String scenarioId;
  final List<String> issues;

  bool get playable => issues.isEmpty;
}

class SuroyReplayCompletionAudit {
  const SuroyReplayCompletionAudit();

  SuroyReplayCompletionAuditResult inspect(
    SuroyReplayScenarioDefinition scenario,
  ) {
    final issues = <String>[];
    final objective = scenario.objective;

    if (scenario.id.isEmpty) {
      issues.add('scenario_id_empty');
    }
    if (scenario.title.isEmpty) {
      issues.add('scenario_title_empty');
    }
    if (objective.id != scenario.id) {
      issues.add('objective_id_mismatch');
    }
    if (scenario.pressure.objectiveId != scenario.id) {
      issues.add('pressure_objective_id_mismatch');
    }
    if (objective.source != SuroyObjectiveSource.replayScenario) {
      issues.add('objective_not_replay_source');
    }
    if (!objective.replayScoreEnabled || !scenario.scoreEnabled) {
      issues.add('replay_scoring_disabled');
    }
    if (scenario.canonicalStoryMutationAllowed) {
      issues.add('canonical_story_mutation_allowed');
    }
    if (objective.storyFlagOnComplete != null) {
      issues.add('story_flag_present');
    }

    switch (objective.kind) {
      case SuroyObjectiveKind.searchRetrieval:
        if (objective.itemId == null || objective.itemId!.isEmpty) {
          issues.add('search_item_missing');
        }
        if (objective.possibleItemHexes.isEmpty) {
          issues.add('search_hexes_missing');
        }
        if (objective.requiredItemCount <= 0) {
          issues.add('search_item_count_invalid');
        }
        if (objective.extractionHex == null) {
          issues.add('search_extraction_missing');
        }
        if (!objective.carrierRules.required ||
            !objective.carrierRules.dropOnDefeat ||
            !objective.carrierRules.carrierMustReachExtraction) {
          issues.add('search_carrier_contract_incomplete');
        }
      case SuroyObjectiveKind.holdGround:
        if (objective.holdHexes.isEmpty) {
          issues.add('hold_hexes_missing');
        }
        if (objective.holdRounds <= 0) {
          issues.add('hold_rounds_invalid');
        }
      case SuroyObjectiveKind.survival:
        if (objective.requiredSurvivalRounds <= 0) {
          issues.add('survival_rounds_invalid');
        }
      case SuroyObjectiveKind.defense:
        if (objective.defenseHexes.isEmpty) {
          issues.add('defense_hexes_missing');
        }
        if (objective.requiredSurvivalRounds <= 0) {
          issues.add('defense_rounds_invalid');
        }
      case SuroyObjectiveKind.escape:
        if (objective.extractionHex == null) {
          issues.add('escape_hex_missing');
        }
        if ((objective.timeLimitRounds ?? 0) <= 0) {
          issues.add('escape_time_limit_invalid');
        }
      case SuroyObjectiveKind.ritualDisruption:
        if (objective.ritualHexes.isEmpty) {
          issues.add('ritual_hexes_missing');
        }
        if (objective.requiredRitualDisruptions <= 0 ||
            objective.requiredRitualDisruptions > objective.ritualHexes.length) {
          issues.add('ritual_required_count_invalid');
        }
      case SuroyObjectiveKind.hunt:
      case SuroyObjectiveKind.extermination:
      case SuroyObjectiveKind.bossObjective:
        issues.add('unsupported_replay_objective_kind');
    }

    return SuroyReplayCompletionAuditResult(
      scenarioId: scenario.id,
      issues: List<String>.unmodifiable(issues),
    );
  }

  void requirePlayable(SuroyReplayScenarioDefinition scenario) {
    final result = inspect(scenario);
    if (result.playable) return;
    throw StateError(
      'Replay scenario ${scenario.id} is not completion-safe: '
      '${result.issues.join(', ')}',
    );
  }

  List<SuroyReplayCompletionAuditResult> inspectCatalog() => [
        for (final id in SuroyReplayScenarioCatalog.expandableScenarioIds)
          inspect(SuroyReplayScenarioCatalog.byId(id)),
      ];

  bool get catalogPlayable =>
      inspectCatalog().every((result) => result.playable);
}
