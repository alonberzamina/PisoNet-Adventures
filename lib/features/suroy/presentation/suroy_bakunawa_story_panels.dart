import '../../story_panels/domain/story_panel_sequence.dart';
import '../domain/suroy_bakunawa_final_battle.dart';

class SuroyBakunawaStoryPanelIds {
  const SuroyBakunawaStoryPanelIds._();

  static const String tributeAftermath = 'book1.final.tribute_aftermath';
  static const String kaptanEntrance = 'book1.final.kaptan_entrance';
  static const String firstBakunawaSign = 'book1.final.first_bakunawa_sign';
  static const String bakunawaRecognized = 'book1.final.bakunawa_recognized';
  static const String firstAnchorBroken = 'book1.final.first_anchor_broken';
  static const String holyRainOne = 'book1.final.holy_rain_one';
  static const String bakunawaExposed = 'book1.final.bakunawa_exposed';
  static const String finalInvocation = 'book1.final.final_invocation';
  static const String holyRainTwo = 'book1.final.holy_rain_two';
  static const String bakunawaDefeated = 'book1.final.bakunawa_defeated';
  static const String kaptanFarewell = 'book1.final.kaptan_farewell';
  static const String chapter20Handoff = 'book1.final.chapter20_handoff';
}

class SuroyBakunawaStoryPanelCatalog {
  const SuroyBakunawaStoryPanelCatalog._();

  static const String placeholderArtwork =
      'assets/courts/approved_siquijor_map_v2.png';

  static const Map<String, StoryPanelSequence> sequences =
      <String, StoryPanelSequence>{
    SuroyBakunawaStoryPanelIds.tributeAftermath: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.tributeAftermath,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'tribute_afterglow',
          artworkAsset: placeholderArtwork,
          caption: 'BOOK 1 — FINAL BATTLE',
          text: 'The light of the Tribute fades. The Court is quieter, but the storm has not ended.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.kaptanEntrance: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.kaptanEntrance,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'kaptan_arrives',
          artworkAsset: placeholderArtwork,
          speaker: 'KAPTAN',
          text: 'Stay behind me. This storm does not belong to the sea.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.firstBakunawaSign: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.firstBakunawaSign,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'shadow_under_storm',
          artworkAsset: placeholderArtwork,
          text: 'Something vast moves beyond the rain. Only a curve of scale and shadow breaks the horizon.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.bakunawaRecognized: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.bakunawaRecognized,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'name_the_shape',
          artworkAsset: placeholderArtwork,
          speaker: 'KAPTAN',
          text: 'Bakunawa... twisted by GABA.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.firstAnchorBroken: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.firstAnchorBroken,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'anchor_break',
          artworkAsset: placeholderArtwork,
          text: 'The GABA anchor cracks. The storm recoils, but another anchor still binds the shroud.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.holyRainOne: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.holyRainOne,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'rain_one_call',
          artworkAsset: placeholderArtwork,
          speaker: 'KAPTAN',
          text: 'Now. Let the rain remember what the darkness tried to hide.',
        ),
        StoryPanelFrame(
          id: 'rain_one_impact',
          artworkAsset: placeholderArtwork,
          text: 'Holy Rain tears through the GABA shroud. Bakunawa is exposed.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.bakunawaExposed: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.bakunawaExposed,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'exposed_reaction',
          artworkAsset: placeholderArtwork,
          text: 'The hidden coils surface at once. The Court shakes under the exposed manifestation.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.finalInvocation: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.finalInvocation,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'invocation_revealed',
          artworkAsset: placeholderArtwork,
          speaker: 'KAPTAN',
          text: 'There. Hold that ground. I only need one more opening.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.holyRainTwo: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.holyRainTwo,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'final_rain_call',
          artworkAsset: placeholderArtwork,
          speaker: 'KAPTAN',
          text: 'Enough.',
        ),
        StoryPanelFrame(
          id: 'final_rain_impact',
          artworkAsset: placeholderArtwork,
          text: 'The second Holy Rain falls through the storm. The GABA manifestation begins to unravel.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.bakunawaDefeated: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.bakunawaDefeated,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'bakunawa_fades',
          artworkAsset: placeholderArtwork,
          text: 'The coils sink back into shadow. What remains of Bakunawa disappears with the storm.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.kaptanFarewell: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.kaptanFarewell,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'kaptan_farewell',
          artworkAsset: placeholderArtwork,
          speaker: 'KAPTAN',
          text: 'You did well.',
        ),
      ],
    ),
    SuroyBakunawaStoryPanelIds.chapter20Handoff: StoryPanelSequence(
      id: SuroyBakunawaStoryPanelIds.chapter20Handoff,
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      firstViewOnly: true,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'chapter20',
          artworkAsset: placeholderArtwork,
          caption: 'CHAPTER 20',
          text: 'The rain softens over Siquijor. The battle is over, but the story is not finished yet.',
        ),
      ],
    ),
  };

  static StoryPanelSequence? sequence(String id) => sequences[id];
}

class SuroyBakunawaStoryPanelBinder {
  const SuroyBakunawaStoryPanelBinder();

  StoryPanelSequence? select({
    required StoryPanelSemanticEvent event,
    required SuroyBakunawaBattleState battle,
    required int anchorsCleared,
  }) {
    String? id;

    if (event == StoryPanelSemanticEvent.bossPhaseChanged &&
        battle.phase == SuroyBakunawaBattlePhase.partialEmergence) {
      id = SuroyBakunawaStoryPanelIds.firstBakunawaSign;
    } else if (event == StoryPanelSemanticEvent.objectiveReached &&
        battle.phase == SuroyBakunawaBattlePhase.anchorBreak &&
        anchorsCleared == 1) {
      id = SuroyBakunawaStoryPanelIds.firstAnchorBroken;
    } else if (event == StoryPanelSemanticEvent.objectiveReached &&
        battle.phase == SuroyBakunawaBattlePhase.holyRainOneReady) {
      id = SuroyBakunawaStoryPanelIds.holyRainOne;
    } else if (event == StoryPanelSemanticEvent.bossPhaseChanged &&
        battle.phase == SuroyBakunawaBattlePhase.exposed) {
      id = SuroyBakunawaStoryPanelIds.bakunawaExposed;
    } else if (event == StoryPanelSemanticEvent.objectiveReached &&
        battle.phase == SuroyBakunawaBattlePhase.finalInvocation) {
      id = SuroyBakunawaStoryPanelIds.finalInvocation;
    } else if (event == StoryPanelSemanticEvent.objectiveReached &&
        battle.phase == SuroyBakunawaBattlePhase.holyRainTwoReady) {
      id = SuroyBakunawaStoryPanelIds.holyRainTwo;
    } else if (event == StoryPanelSemanticEvent.victory) {
      id = SuroyBakunawaStoryPanelIds.bakunawaDefeated;
    } else if (event == StoryPanelSemanticEvent.defeat) {
      return const StoryPanelSequence(
        id: 'book1.final.defeat',
        sourceMode: StoryPanelSourceMode.suroyStory,
        presentationMode: StoryPanelPresentationMode.blocking,
        frames: <StoryPanelFrame>[
          StoryPanelFrame(
            id: 'defeat',
            artworkAsset: SuroyBakunawaStoryPanelCatalog.placeholderArtwork,
            text: 'The storm closes around KAPTAN before the invocation can be completed.',
          ),
        ],
      );
    } else if (event == StoryPanelSemanticEvent.waveStarted) {
      return StoryPanelSequence(
        id: 'book1.final.wave_${battle.activeWave}',
        sourceMode: StoryPanelSourceMode.suroyStory,
        presentationMode: StoryPanelPresentationMode.blocking,
        frames: <StoryPanelFrame>[
          StoryPanelFrame(
            id: 'wave_${battle.activeWave}',
            artworkAsset: SuroyBakunawaStoryPanelCatalog.placeholderArtwork,
            text: 'Another wave of GABA manifestations pushes into the Court.',
          ),
        ],
      );
    }

    return id == null ? null : SuroyBakunawaStoryPanelCatalog.sequence(id);
  }
}
