import '../domain/suroy_bakunawa_final_battle.dart';

enum SuroyBakunawaVisualPhase {
  hidden,
  partialEmergence,
  shrouded,
  exposed,
  finalInvocation,
  defeated,
  overwhelmed,
}

class SuroyBakunawaBattlefieldPresentation {
  const SuroyBakunawaBattlefieldPresentation({
    required this.visualPhase,
    required this.stormIntensity,
    required this.showSeaCoils,
    required this.showHeadSilhouette,
    required this.showAttackTelegraph,
    required this.showAnchorPulse,
    required this.showInvocationGlow,
    required this.caption,
  });

  final SuroyBakunawaVisualPhase visualPhase;
  final double stormIntensity;
  final bool showSeaCoils;
  final bool showHeadSilhouette;
  final bool showAttackTelegraph;
  final bool showAnchorPulse;
  final bool showInvocationGlow;
  final String caption;

  static SuroyBakunawaBattlefieldPresentation fromBattle(
    SuroyBakunawaBattleState battle,
  ) {
    switch (battle.phase) {
      case SuroyBakunawaBattlePhase.dormant:
        return const SuroyBakunawaBattlefieldPresentation(
          visualPhase: SuroyBakunawaVisualPhase.hidden,
          stormIntensity: .16,
          showSeaCoils: false,
          showHeadSilhouette: false,
          showAttackTelegraph: false,
          showAnchorPulse: false,
          showInvocationGlow: false,
          caption: 'The sea is too quiet.',
        );
      case SuroyBakunawaBattlePhase.partialEmergence:
      case SuroyBakunawaBattlePhase.anchorBreak:
        return SuroyBakunawaBattlefieldPresentation(
          visualPhase: battle.phase ==
                  SuroyBakunawaBattlePhase.partialEmergence
              ? SuroyBakunawaVisualPhase.partialEmergence
              : SuroyBakunawaVisualPhase.shrouded,
          stormIntensity: .64,
          showSeaCoils: true,
          showHeadSilhouette: true,
          showAttackTelegraph: battle.round.isEven,
          showAnchorPulse: true,
          showInvocationGlow: false,
          caption: 'Only fragments of Bakunawa can be seen through the GABA storm.',
        );
      case SuroyBakunawaBattlePhase.holyRainOneReady:
        return const SuroyBakunawaBattlefieldPresentation(
          visualPhase: SuroyBakunawaVisualPhase.shrouded,
          stormIntensity: .72,
          showSeaCoils: true,
          showHeadSilhouette: true,
          showAttackTelegraph: false,
          showAnchorPulse: false,
          showInvocationGlow: false,
          caption: 'GABA Bakunawa waits beneath a dark shroud.',
        );
      case SuroyBakunawaBattlePhase.exposed:
        return const SuroyBakunawaBattlefieldPresentation(
          visualPhase: SuroyBakunawaVisualPhase.exposed,
          stormIntensity: .88,
          showSeaCoils: true,
          showHeadSilhouette: true,
          showAttackTelegraph: true,
          showAnchorPulse: false,
          showInvocationGlow: false,
          caption: 'The shroud weakens around Bakunawa.',
        );
      case SuroyBakunawaBattlePhase.finalInvocation:
      case SuroyBakunawaBattlePhase.holyRainTwoReady:
        return SuroyBakunawaBattlefieldPresentation(
          visualPhase: SuroyBakunawaVisualPhase.finalInvocation,
          stormIntensity: .78,
          showSeaCoils: true,
          showHeadSilhouette: true,
          showAttackTelegraph:
              battle.phase == SuroyBakunawaBattlePhase.finalInvocation,
          showAnchorPulse: false,
          showInvocationGlow: true,
          caption: battle.holyRainCasts == 2
              ? 'GABA Bakunawa has fully manifested. Finish it with Kidlat Suntok.'
              : 'Holy Rain can reveal Bakunawa.',
        );
      case SuroyBakunawaBattlePhase.victory:
        return const SuroyBakunawaBattlefieldPresentation(
          visualPhase: SuroyBakunawaVisualPhase.defeated,
          stormIntensity: .18,
          showSeaCoils: false,
          showHeadSilhouette: false,
          showAttackTelegraph: false,
          showAnchorPulse: false,
          showInvocationGlow: true,
          caption: 'The GABA storm collapses as Bakunawa disappears.',
        );
      case SuroyBakunawaBattlePhase.failure:
        return const SuroyBakunawaBattlefieldPresentation(
          visualPhase: SuroyBakunawaVisualPhase.overwhelmed,
          stormIntensity: 1,
          showSeaCoils: true,
          showHeadSilhouette: true,
          showAttackTelegraph: false,
          showAnchorPulse: false,
          showInvocationGlow: false,
          caption: 'The storm closes around KAPTAN.',
        );
    }
  }
}
