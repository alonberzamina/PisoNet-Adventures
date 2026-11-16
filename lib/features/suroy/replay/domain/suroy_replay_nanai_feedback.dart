import '../../objectives/domain/suroy_objective_pressure.dart';
import '../domain/suroy_replay_court_runtime.dart';
import 'suroy_replay_gaba_tactical_runtime.dart';

class SuroyNanaiFeedbackState {
  const SuroyNanaiFeedbackState({
    this.surfacedPersonalities = const <SuroyGabaPersonality>{},
  });

  final Set<SuroyGabaPersonality> surfacedPersonalities;

  bool hasSurfaced(SuroyGabaPersonality personality) =>
      surfacedPersonalities.contains(personality);

  SuroyNanaiFeedbackState markSurfaced(
    SuroyGabaPersonality personality,
  ) =>
      SuroyNanaiFeedbackState(
        surfacedPersonalities: <SuroyGabaPersonality>{
          ...surfacedPersonalities,
          personality,
        },
      );
}

class SuroyNanaiTacticalFeedback {
  const SuroyNanaiTacticalFeedback({
    required this.personality,
    required this.title,
    required this.message,
  });

  final SuroyGabaPersonality personality;
  final String title;
  final String message;
}

class SuroyNanaiFeedbackResult {
  const SuroyNanaiFeedbackResult({
    required this.state,
    this.feedback,
  });

  final SuroyNanaiFeedbackState state;
  final SuroyNanaiTacticalFeedback? feedback;
}

class SuroyReplayNanaiFeedbackRuntime {
  const SuroyReplayNanaiFeedbackRuntime();

  SuroyNanaiFeedbackResult resolveAfterGabaTurn({
    required SuroyReplayCourtState court,
    required SuroyNanaiFeedbackState state,
  }) {
    final activeKinds = <SuroyGabaBeingKind>{
      for (final enemy in court.session.pveState.activeEnemies) enemy.being,
    };

    final candidates = <SuroyNanaiTacticalFeedback>[
      if (court.session.carrierBeingId != null &&
          activeKinds.contains(SuroyGabaBeingKind.tiyanak))
        const SuroyNanaiTacticalFeedback(
          personality: SuroyGabaPersonality.carrierHarrierTiyanak,
          title: 'THE CARRIER IS MARKED',
          message:
              'That Tiyanak noticed who carries the key. Keep the carrier protected.',
        ),
      if (activeKinds.contains(SuroyGabaBeingKind.aswang) &&
          court.party.activeBeings.length >= 2)
        const SuroyNanaiTacticalFeedback(
          personality: SuroyGabaPersonality.isolatedHunterAswang,
          title: 'DO NOT STRAY TOO FAR',
          message:
              'That Aswang is circling whoever stands alone. Keep nearby support.',
        ),
      if (activeKinds.contains(SuroyGabaBeingKind.tikbalang) &&
          court.party.activeBeings.length >= 2)
        const SuroyNanaiTacticalFeedback(
          personality: SuroyGabaPersonality.chargingTikbalang,
          title: 'BREAK THE CLUSTER',
          message:
              'The Tikbalang is gathering speed toward grouped Beings. Spread before it closes in.',
        ),
      if (activeKinds.contains(SuroyGabaBeingKind.kapre))
        const SuroyNanaiTacticalFeedback(
          personality: SuroyGabaPersonality.zoneAnchorKapre,
          title: 'IT WANTS THAT GROUND',
          message:
              'The Kapre is trying to claim a strong position. Do not let it settle there freely.',
        ),
      if (activeKinds.contains(SuroyGabaBeingKind.sirena))
        const SuroyNanaiTacticalFeedback(
          personality: SuroyGabaPersonality.waterStalkerSirena,
          title: 'WATCH THE WATER',
          message:
              'The Sirena is using Water to shape its approach. Mind the route it is taking.',
        ),
      if (activeKinds.contains(SuroyGabaBeingKind.duwende))
        const SuroyNanaiTacticalFeedback(
          personality: SuroyGabaPersonality.territorialDuwende,
          title: 'THE GROUND MATTERS',
          message:
              'That Duwende is guarding territory instead of simply chasing you.',
        ),
    ];

    for (final candidate in candidates) {
      if (!state.hasSurfaced(candidate.personality)) {
        return SuroyNanaiFeedbackResult(
          state: state.markSurfaced(candidate.personality),
          feedback: candidate,
        );
      }
    }

    return SuroyNanaiFeedbackResult(state: state);
  }
}
