import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_encounter_state.dart';
import 'suroy_aftermath_presentation.dart';
import 'suroy_endgame_cinematic_contract.dart';
import 'suroy_endgame_court_bridge.dart';

class SuroyStoryHudViewModel {
  const SuroyStoryHudViewModel({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.objective,
    required this.showObjective,
    required this.showFreeSuroyUnlocked,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String objective;
  final bool showObjective;
  final bool showFreeSuroyUnlocked;

  static SuroyStoryHudViewModel fromState({
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
    required SuroyEndgameCourtProjection projection,
    required SuroyEndgameCinematicStage cinematicStage,
    required SuroyAftermathPresentation aftermath,
  }) {
    if (campaign.freeSuroyUnlocked) {
      return const SuroyStoryHudViewModel(
        eyebrow: 'STORY COMPLETE',
        title: 'THE JOURNEY CONTINUES',
        body: 'The Epilogue is ready. Free Suroy has been unlocked.',
        objective: '',
        showObjective: false,
        showFreeSuroyUnlocked: true,
      );
    }

    if (aftermath.stage == SuroyAftermathVisualStage.chapter20Ready) {
      return const SuroyStoryHudViewModel(
        eyebrow: 'CHAPTER 20',
        title: 'THE AFTERMATH',
        body: 'The storm has passed. KAPTAN lingers for one final moment.',
        objective: 'Complete the aftermath.',
        showObjective: true,
        showFreeSuroyUnlocked: false,
      );
    }

    if (aftermath.stage == SuroyAftermathVisualStage.victorySettling) {
      return const SuroyStoryHudViewModel(
        eyebrow: 'VICTORY',
        title: 'THE LEVIATHAN FALLS',
        body: 'Holy Rain has broken the darkness over Siquijor.',
        objective: 'Continue to Chapter 20.',
        showObjective: true,
        showFreeSuroyUnlocked: false,
      );
    }

    if (encounter.phase == SuroyEncounterPhase.climax) {
      return const SuroyStoryHudViewModel(
        eyebrow: 'CLIMAX',
        title: 'KAPTAN AND THE LEVIATHAN',
        body: 'Call the Holy Rain and break the Leviathan shroud.',
        objective: 'Defeat the Leviathan.',
        showObjective: true,
        showFreeSuroyUnlocked: false,
      );
    }

    if (encounter.phase == SuroyEncounterPhase.legendaryManifestation) {
      return const SuroyStoryHudViewModel(
        eyebrow: 'LEGENDARY SUMMON',
        title: 'THE GOLD COIN AWAKENS',
        body: 'The tribute has reached the Core. Something ancient answers.',
        objective: 'Witness KAPTAN manifest.',
        showObjective: true,
        showFreeSuroyUnlocked: false,
      );
    }

    if (encounter.phase == SuroyEncounterPhase.tributeTransition ||
        cinematicStage != SuroyEndgameCinematicStage.idle) {
      return const SuroyStoryHudViewModel(
        eyebrow: 'TRIBUTE SUMMON',
        title: 'THE COMPANIONS CHOOSE',
        body: 'Aswang, Tikbalang, and Duwende willingly return their manifestations to the Core.',
        objective: 'Complete the Tribute Summon.',
        showObjective: true,
        showFreeSuroyUnlocked: false,
      );
    }

    return SuroyStoryHudViewModel(
      eyebrow: 'SUROY STORY MODE',
      title: 'COURT 15 — SIQUIJOR',
      body: projection.tributeActionAvailable
          ? 'The Gold Coin of KAPTAN is ready. Your companions stand with you.'
          : 'The endgame encounter is waiting.',
      objective: projection.tributeActionAvailable
          ? 'Begin the Tribute Summon.'
          : 'Continue the story.',
      showObjective: true,
      showFreeSuroyUnlocked: false,
    );
  }
}
