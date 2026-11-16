import 'story_panel_sequence.dart';

/// Visual-novel / battle-cut-in authoring for the Davao endgame opening.
///
/// The existing Story Panel system remains the presentation authority. M74
/// only supplies the authored sequences; it does not introduce another
/// cinematic controller.
class SuroyBook1EndgameDavaoStoryPanels {
  const SuroyBook1EndgameDavaoStoryPanels._();

  static const opening = StoryPanelSequence(
    id: 'book1.endgame.davao.opening',
    sourceMode: StoryPanelSourceMode.suroyStory,
    presentationMode: StoryPanelPresentationMode.blocking,
    firstViewOnly: true,
    frames: <StoryPanelFrame>[
      StoryPanelFrame(
        id: 'davao_kapre_alone',
        artworkAsset: 'assets/images/courts/davao.png',
        caption: 'Davao forest',
        text: 'Kapre stands alone near the heart of the forest.',
      ),
      StoryPanelFrame(
        id: 'davao_pressure_approaches',
        artworkAsset: 'assets/images/courts/davao.png',
        text: 'Movement answers from beyond the trees.',
      ),
      StoryPanelFrame(
        id: 'davao_trio_arrives',
        artworkAsset: 'assets/images/courts/davao.png',
        text:
            'The boy arrives with Aswang, Tikbalang, and Duwende already manifested.',
      ),
    ],
  );

  static const waveOneCleared = StoryPanelSequence(
    id: 'book1.endgame.davao.wave1_cleared',
    sourceMode: StoryPanelSourceMode.suroyStory,
    presentationMode: StoryPanelPresentationMode.blocking,
    frames: <StoryPanelFrame>[
      StoryPanelFrame(
        id: 'davao_more_are_coming',
        artworkAsset: 'assets/images/courts/davao.png',
        speaker: 'KAPRE',
        text: 'Stay near.',
      ),
      StoryPanelFrame(
        id: 'davao_duwende_warning',
        artworkAsset: 'assets/images/courts/davao.png',
        speaker: 'DUWENDE',
        text: 'More.',
      ),
    ],
  );

  /// The transition itself is intentionally anonymous: only a Coin-flip
  /// visual motif is authored. No owner/user is identified.
  static const coinFlipTransition = StoryPanelSequence(
    id: 'book1.endgame.davao.coin_flip',
    sourceMode: StoryPanelSourceMode.suroyStory,
    presentationMode: StoryPanelPresentationMode.blocking,
    frames: <StoryPanelFrame>[
      StoryPanelFrame(
        id: 'davao_coin_edge',
        artworkAsset: 'assets/images/coins/coin_edge.png',
        text: '',
        speaker: null,
      ),
      StoryPanelFrame(
        id: 'davao_coin_flip',
        artworkAsset: 'assets/images/coins/coin_flip.png',
        text: '',
        speaker: null,
      ),
    ],
  );
}
