import '../../objectives/domain/suroy_objective_definition.dart';
import '../domain/suroy_replay_scenario.dart';
import '../domain/suroy_replay_session.dart';

enum SuroyReplayCourtAction {
  search,
  extract,
  escape,
  disrupt,
}

class SuroyReplayScenarioPresentation {
  const SuroyReplayScenarioPresentation({
    required this.setupTitle,
    required this.setupSubtitle,
    required this.setupBody,
    required this.courtObjectiveLabel,
    this.action,
    this.actionLabel,
  });

  final String setupTitle;
  final String setupSubtitle;
  final String setupBody;
  final String courtObjectiveLabel;
  final SuroyReplayCourtAction? action;
  final String? actionLabel;
}

enum SuroyReplayObjectiveHexRole {
  none,
  search,
  hold,
  defend,
  extraction,
  escape,
  ritual,
}

class SuroyReplayObjectivePresentation {
  const SuroyReplayObjectivePresentation._();

  static SuroyReplayScenarioPresentation forScenarioId(String id) {
    switch (id) {
      case SuroyReplayScenarioCatalog.lostKeyId:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'GABA INCURSION',
          setupSubtitle: 'LOST KEY',
          setupBody:
              'Recover the missing key, survive GABA pressure, and reach extraction with the carrier.',
          courtObjectiveLabel: 'SEARCH / EXTRACT',
          action: SuroyReplayCourtAction.search,
          actionLabel: 'SEARCH',
        );
      case SuroyReplayScenarioCatalog.holdGroundId:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'HOLD GROUND',
          setupSubtitle: 'WARDED CLEARING',
          setupBody:
              'Reach the marked ground and keep at least one allied Being there while GABA pressure builds.',
          courtObjectiveLabel: 'HOLD THE MARKED HEXES',
        );
      case SuroyReplayScenarioCatalog.survivalId:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'SURVIVAL',
          setupSubtitle: 'NIGHT WATCH',
          setupBody:
              'Keep your party alive through the required number of GABA rounds.',
          courtObjectiveLabel: 'SURVIVE THE PRESSURE',
        );
      case SuroyReplayScenarioCatalog.defenseId:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'DEFENSE',
          setupSubtitle: 'LANTERN GUARD',
          setupBody:
              'Prevent GABA from occupying the marked defense hex until the watch is complete.',
          courtObjectiveLabel: 'KEEP GABA OFF THE DEFENSE HEX',
        );
      case SuroyReplayScenarioCatalog.escapeId:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'ESCAPE',
          setupSubtitle: 'BREAKTHROUGH',
          setupBody:
              'Reach the marked escape edge before the round limit closes in.',
          courtObjectiveLabel: 'REACH THE ESCAPE HEX',
          action: SuroyReplayCourtAction.escape,
          actionLabel: 'ESCAPE',
        );
      case SuroyReplayScenarioCatalog.ritualDisruptionId:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'RITUAL DISRUPTION',
          setupSubtitle: 'GABA KNOTS',
          setupBody:
              'Move onto marked ritual hexes and disrupt enough GABA knots to break the pattern.',
          courtObjectiveLabel: 'DISRUPT THE MARKED GABA KNOTS',
          action: SuroyReplayCourtAction.disrupt,
          actionLabel: 'DISRUPT',
        );
      default:
        return const SuroyReplayScenarioPresentation(
          setupTitle: 'SUROY REPLAY',
          setupSubtitle: 'OBJECTIVE',
          setupBody: 'Complete the active Replay objective.',
          courtObjectiveLabel: 'COMPLETE THE OBJECTIVE',
        );
    }
  }

  static String status(SuroyReplaySession session) {
    final objective = session.scenario.objective;
    final state = session.objectiveState;

    switch (objective.kind) {
      case SuroyObjectiveKind.searchRetrieval:
        if (session.completed) return 'Extraction complete.';
        if (session.hasKey) {
          return session.carrierBeingId == null
              ? 'Key recovered. Assign an active carrier.'
              : 'Key recovered. Bring the carrier to extraction.';
        }
        return 'Search the marked candidate area for the Lost Key.';
      case SuroyObjectiveKind.holdGround:
        return 'Held ${state.heldRounds}/${objective.holdRounds} rounds.';
      case SuroyObjectiveKind.survival:
        return 'Survived ${state.survivalRounds}/${objective.requiredSurvivalRounds} rounds.';
      case SuroyObjectiveKind.defense:
        return state.defenseIntact
            ? 'Defense intact · ${state.survivalRounds}/${objective.requiredSurvivalRounds} rounds.'
            : 'The defense position was overrun.';
      case SuroyObjectiveKind.escape:
        final limit = objective.timeLimitRounds;
        return limit == null
            ? 'Reach the marked escape hex.'
            : 'Round ${state.round}/$limit · reach the marked escape hex.';
      case SuroyObjectiveKind.ritualDisruption:
        return 'Knots disrupted ${state.ritualsDisrupted}/${objective.requiredRitualDisruptions}.';
      case SuroyObjectiveKind.hunt:
        return 'Targets defeated ${state.eliminations}/${objective.requiredEliminations}.';
      case SuroyObjectiveKind.extermination:
        return 'GABA eliminated ${state.eliminations}/${objective.requiredEliminations}.';
      case SuroyObjectiveKind.bossObjective:
        return 'Complete the authored boss objective.';
    }
  }

  static String shortHud(SuroyReplaySession session) {
    final objective = session.scenario.objective;
    final state = session.objectiveState;
    switch (objective.kind) {
      case SuroyObjectiveKind.searchRetrieval:
        return session.hasKey ? 'KEY: CARRIED' : 'KEY: SEARCHING';
      case SuroyObjectiveKind.holdGround:
        return 'HOLD ${state.heldRounds}/${objective.holdRounds}';
      case SuroyObjectiveKind.survival:
        return 'SURVIVE ${state.survivalRounds}/${objective.requiredSurvivalRounds}';
      case SuroyObjectiveKind.defense:
        return 'DEFEND ${state.survivalRounds}/${objective.requiredSurvivalRounds}';
      case SuroyObjectiveKind.escape:
        return 'ESCAPE R${state.round}';
      case SuroyObjectiveKind.ritualDisruption:
        return 'KNOTS ${state.ritualsDisrupted}/${objective.requiredRitualDisruptions}';
      case SuroyObjectiveKind.hunt:
        return 'HUNT ${state.eliminations}/${objective.requiredEliminations}';
      case SuroyObjectiveKind.extermination:
        return 'CLEAR ${state.eliminations}/${objective.requiredEliminations}';
      case SuroyObjectiveKind.bossObjective:
        return 'BOSS OBJECTIVE';
    }
  }

  static bool isObjectiveHex(SuroyReplaySession session, int hex) {
    final objective = session.scenario.objective;
    return objective.holdHexes.contains(hex) ||
        objective.defenseHexes.contains(hex) ||
        objective.ritualHexes.contains(hex);
  }

  static SuroyReplayCourtAction? courtAction(SuroyReplaySession session) {
    final objective = session.scenario.objective;
    if (objective.kind == SuroyObjectiveKind.searchRetrieval) {
      return session.hasKey
          ? SuroyReplayCourtAction.extract
          : SuroyReplayCourtAction.search;
    }
    return forScenarioId(session.scenario.id).action;
  }

  static String? courtActionLabel(SuroyReplaySession session) {
    final action = courtAction(session);
    switch (action) {
      case SuroyReplayCourtAction.search:
        return 'SEARCH';
      case SuroyReplayCourtAction.extract:
        return 'EXTRACT';
      case SuroyReplayCourtAction.escape:
        return 'ESCAPE';
      case SuroyReplayCourtAction.disrupt:
        return 'DISRUPT';
      case null:
        return null;
    }
  }

  static SuroyReplayObjectiveHexRole roleForHex(
    SuroyReplaySession session,
    int hex,
  ) {
    final objective = session.scenario.objective;

    if (objective.kind == SuroyObjectiveKind.searchRetrieval &&
        !session.hasKey &&
        objective.possibleItemHexes.contains(hex)) {
      return SuroyReplayObjectiveHexRole.search;
    }
    if (objective.kind == SuroyObjectiveKind.holdGround &&
        objective.holdHexes.contains(hex)) {
      return SuroyReplayObjectiveHexRole.hold;
    }
    if (objective.kind == SuroyObjectiveKind.defense &&
        objective.defenseHexes.contains(hex)) {
      return SuroyReplayObjectiveHexRole.defend;
    }
    if (objective.kind == SuroyObjectiveKind.ritualDisruption &&
        objective.ritualHexes.contains(hex)) {
      return SuroyReplayObjectiveHexRole.ritual;
    }
    if (objective.extractionHex == hex) {
      return objective.kind == SuroyObjectiveKind.escape
          ? SuroyReplayObjectiveHexRole.escape
          : SuroyReplayObjectiveHexRole.extraction;
    }
    return SuroyReplayObjectiveHexRole.none;
  }

  static String? roleLabel(SuroyReplayObjectiveHexRole role) {
    switch (role) {
      case SuroyReplayObjectiveHexRole.search:
        return 'SEARCH';
      case SuroyReplayObjectiveHexRole.hold:
        return 'HOLD';
      case SuroyReplayObjectiveHexRole.defend:
        return 'DEFEND';
      case SuroyReplayObjectiveHexRole.extraction:
        return 'EXTRACT';
      case SuroyReplayObjectiveHexRole.escape:
        return 'EXIT';
      case SuroyReplayObjectiveHexRole.ritual:
        return 'KNOT';
      case SuroyReplayObjectiveHexRole.none:
        return null;
    }
  }

  static bool actionReady(
    SuroyReplaySession session, {
    required int? selectedBeingHex,
  }) {
    if (selectedBeingHex == null || session.completed || session.failed) {
      return false;
    }

    final objective = session.scenario.objective;
    switch (courtAction(session)) {
      case SuroyReplayCourtAction.search:
        return objective.possibleItemHexes.contains(selectedBeingHex);
      case SuroyReplayCourtAction.extract:
      case SuroyReplayCourtAction.escape:
        return objective.extractionHex == selectedBeingHex;
      case SuroyReplayCourtAction.disrupt:
        return objective.ritualHexes.contains(selectedBeingHex);
      case null:
        return false;
    }
  }

  static String tacticalHint(
    SuroyReplaySession session, {
    required int? selectedBeingHex,
  }) {
    final objective = session.scenario.objective;

    if (session.completed) return 'Objective complete. View results.';
    if (session.failed) return 'Objective failed. Return to results.';

    switch (objective.kind) {
      case SuroyObjectiveKind.searchRetrieval:
        if (!session.hasKey) {
          return actionReady(
            session,
            selectedBeingHex: selectedBeingHex,
          )
              ? 'Search this marked hex.'
              : 'Move the selected Being onto a SEARCH hex.';
        }
        return actionReady(
          session,
          selectedBeingHex: selectedBeingHex,
        )
            ? 'The carrier is at extraction. Extract now.'
            : 'Bring the Key carrier to the EXTRACT hex.';
      case SuroyObjectiveKind.holdGround:
        return 'End the GABA turn with an allied Being standing on a HOLD hex.';
      case SuroyObjectiveKind.survival:
        return 'Keep at least one allied Being active through the next GABA turn.';
      case SuroyObjectiveKind.defense:
        return 'Keep every active GABA Being off the DEFEND hex.';
      case SuroyObjectiveKind.escape:
        return actionReady(
          session,
          selectedBeingHex: selectedBeingHex,
        )
            ? 'The selected Being reached EXIT. Escape now.'
            : 'Move the selected Being onto the EXIT hex before time expires.';
      case SuroyObjectiveKind.ritualDisruption:
        return actionReady(
          session,
          selectedBeingHex: selectedBeingHex,
        )
            ? 'Disrupt this GABA knot.'
            : 'Move the selected Being onto a KNOT hex.';
      case SuroyObjectiveKind.hunt:
        return 'Defeat the marked GABA targets.';
      case SuroyObjectiveKind.extermination:
        return 'Eliminate the required GABA Beings.';
      case SuroyObjectiveKind.bossObjective:
        return 'Complete the authored boss objective.';
    }
  }

}
