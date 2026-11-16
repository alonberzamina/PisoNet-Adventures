import '../../objectives/domain/suroy_objective_definition.dart';
import '../../objectives/domain/suroy_objective_engine.dart';
import 'suroy_replay_session.dart';

enum SuroyReplayOutcomeKind {
  active,
  victory,
  failure,
}

class SuroyReplayOutcomePresentation {
  const SuroyReplayOutcomePresentation({
    required this.kind,
    required this.title,
    required this.body,
    required this.nanaiLine,
  });

  final SuroyReplayOutcomeKind kind;
  final String title;
  final String body;
  final String nanaiLine;

  bool get finished => kind != SuroyReplayOutcomeKind.active;
}

class SuroyReplayOutcomeRuntime {
  const SuroyReplayOutcomeRuntime();

  SuroyReplaySession failIfPartyOverwhelmed({
    required SuroyReplaySession session,
    required bool hasActiveAlliedBeing,
  }) {
    if (session.completed || session.failed || hasActiveAlliedBeing) {
      return session;
    }

    return session.copyWith(
      objectiveState: session.objectiveState.copyWith(
        status: SuroyObjectiveStatus.failed,
      ),
    );
  }

  SuroyReplayOutcomePresentation present(SuroyReplaySession session) {
    if (!session.completed && !session.failed) {
      return const SuroyReplayOutcomePresentation(
        kind: SuroyReplayOutcomeKind.active,
        title: 'REPLAY ACTIVE',
        body: 'The objective is still in progress.',
        nanaiLine: 'Keep reading the Court. The GABA are still moving.',
      );
    }

    if (session.completed) {
      return _victory(session);
    }

    return _failure(session);
  }

  SuroyReplayOutcomePresentation _victory(SuroyReplaySession session) {
    switch (session.scenario.objective.kind) {
      case SuroyObjectiveKind.searchRetrieval:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'KEY RECOVERED',
          body: 'The Lost Key reached extraction safely.',
          nanaiLine: 'Good. You did not let the GABA decide who carried it home.',
        );
      case SuroyObjectiveKind.holdGround:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'GROUND HELD',
          body: 'The warded ground remained in your hands through the required pressure.',
          nanaiLine: 'Some victories are simply refusing to be moved.',
        );
      case SuroyObjectiveKind.survival:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'DAWN HELD',
          body: 'The party endured every required round of the Night Watch.',
          nanaiLine: 'You lasted long enough for the dark to lose its advantage.',
        );
      case SuroyObjectiveKind.defense:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'LANTERN GUARDED',
          body: 'The protected position remained intact until the watch ended.',
          nanaiLine: 'A light only matters if someone stays when the shadows come close.',
        );
      case SuroyObjectiveKind.escape:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'BREAKTHROUGH',
          body: 'An allied Being reached the escape point before the route closed.',
          nanaiLine: 'Knowing when to leave is also part of surviving.',
        );
      case SuroyObjectiveKind.ritualDisruption:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'RITUAL BROKEN',
          body: 'Enough GABA knots were disrupted to collapse the ritual pattern.',
          nanaiLine: 'Once the pattern breaks, the darkness has to begin again.',
        );
      case SuroyObjectiveKind.hunt:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'HUNT COMPLETE',
          body: 'The required GABA targets were defeated.',
          nanaiLine: 'The trail ends here.',
        );
      case SuroyObjectiveKind.extermination:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'AREA CLEARED',
          body: 'The required GABA presence was eliminated.',
          nanaiLine: 'The ground is quiet again, for now.',
        );
      case SuroyObjectiveKind.bossObjective:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.victory,
          title: 'OBJECTIVE COMPLETE',
          body: 'The authored boss objective was completed.',
          nanaiLine: 'Remember what worked. Greater GABA rarely repeat a lesson kindly.',
        );
    }
  }

  SuroyReplayOutcomePresentation _failure(SuroyReplaySession session) {
    final objective = session.scenario.objective;

    if (objective.kind == SuroyObjectiveKind.defense &&
        !session.objectiveState.defenseIntact) {
      return const SuroyReplayOutcomePresentation(
        kind: SuroyReplayOutcomeKind.failure,
        title: 'POSITION OVERRUN',
        body: 'A GABA Being reached the protected defense hex.',
        nanaiLine: 'They did not need to defeat everyone. They only needed that ground.',
      );
    }

    if (objective.kind == SuroyObjectiveKind.escape &&
        objective.timeLimitRounds != null &&
        session.objectiveState.round > objective.timeLimitRounds!) {
      return const SuroyReplayOutcomePresentation(
        kind: SuroyReplayOutcomeKind.failure,
        title: 'ROUTE CLOSED',
        body: 'The escape point was not reached before the round limit expired.',
        nanaiLine: 'Next time, decide earlier which fights are worth stopping for.',
      );
    }

    switch (objective.kind) {
      case SuroyObjectiveKind.searchRetrieval:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'KEY LEFT BEHIND',
          body: 'No allied Being remained able to complete the recovery.',
          nanaiLine: 'The key can wait. A lost party cannot carry anything home.',
        );
      case SuroyObjectiveKind.holdGround:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'GROUND LOST',
          body: 'The party was overwhelmed before the hold could be completed.',
          nanaiLine: 'Holding ground is useless if no one remains to hold it.',
        );
      case SuroyObjectiveKind.survival:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'NIGHT WATCH BROKEN',
          body: 'The party was overwhelmed before the required rounds were survived.',
          nanaiLine: 'Survival does not ask who struck hardest. Only who was still standing.',
        );
      case SuroyObjectiveKind.defense:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'GUARD BROKEN',
          body: 'The party could no longer protect the defense position.',
          nanaiLine: 'A defense ends when there is no one left to answer the next attack.',
        );
      case SuroyObjectiveKind.escape:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'ESCAPE FAILED',
          body: 'The party was overwhelmed before reaching the escape point.',
          nanaiLine: 'A path out only matters while someone can still walk it.',
        );
      case SuroyObjectiveKind.ritualDisruption:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'RITUAL HOLDS',
          body: 'The party was overwhelmed before enough GABA knots were broken.',
          nanaiLine: 'You weakened the pattern, but not enough to make it fall.',
        );
      case SuroyObjectiveKind.hunt:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'HUNT FAILED',
          body: 'The required GABA targets remain.',
          nanaiLine: 'A hunter who cannot return has learned nothing from the trail.',
        );
      case SuroyObjectiveKind.extermination:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'AREA CONTESTED',
          body: 'The required GABA presence remains active.',
          nanaiLine: 'The place is not clear yet.',
        );
      case SuroyObjectiveKind.bossObjective:
        return const SuroyReplayOutcomePresentation(
          kind: SuroyReplayOutcomeKind.failure,
          title: 'OBJECTIVE FAILED',
          body: 'The authored boss objective was not completed.',
          nanaiLine: 'A greater GABA can be studied even in defeat.',
        );
    }
  }
}
