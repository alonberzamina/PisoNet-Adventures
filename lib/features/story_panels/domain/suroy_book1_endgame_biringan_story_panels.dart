import 'story_panel_sequence.dart';

/// Biringan arrival and anonymous transition cue using the existing Story
/// Panel Sequence presentation system.
class SuroyBook1EndgameBiringanStoryPanels {
  const SuroyBook1EndgameBiringanStoryPanels._();

  static const arrival = StoryPanelSequence(
    id: 'book1.endgame.biringan.arrival',
    sourceMode: StoryPanelSourceMode.suroyStory,
    presentationMode: StoryPanelPresentationMode.blocking,
    firstViewOnly: true,
    frames: <StoryPanelFrame>[
      StoryPanelFrame(
        id: 'biringan_arrival',
        artworkAsset: 'assets/images/courts/biringan.png',
        caption: 'Biringan',
        text: 'The battlefield returns somewhere impossible.',
      ),
      StoryPanelFrame(
        id: 'biringan_pressure_waiting',
        artworkAsset: 'assets/images/courts/biringan.png',
        speaker: 'KAPRE',
        text: 'They are already here.',
      ),
    ],
  );

  static const waveOneCleared = StoryPanelSequence(
    id: 'book1.endgame.biringan.wave1_cleared',
    sourceMode: StoryPanelSourceMode.suroyStory,
    presentationMode: StoryPanelPresentationMode.blocking,
    frames: <StoryPanelFrame>[
      StoryPanelFrame(
        id: 'biringan_boy_question',
        artworkAsset: 'assets/images/courts/biringan.png',
        text: 'The boy looks toward the shifting edge of the court.',
      ),
      StoryPanelFrame(
        id: 'biringan_pressure_returns',
        artworkAsset: 'assets/images/courts/biringan.png',
        speaker: 'ASWANG',
        text: 'More are coming.',
      ),
    ],
  );

  /// No owner, hand, face, or identity is shown.
  static const coinFlipTransition = StoryPanelSequence(
    id: 'book1.endgame.biringan.coin_flip',
    sourceMode: StoryPanelSourceMode.suroyStory,
    presentationMode: StoryPanelPresentationMode.blocking,
    frames: <StoryPanelFrame>[
      StoryPanelFrame(
        id: 'biringan_coin_edge',
        artworkAsset: 'assets/images/coins/coin_edge.png',
        text: '',
        speaker: null,
      ),
      StoryPanelFrame(
        id: 'biringan_coin_flip',
        artworkAsset: 'assets/images/coins/coin_flip.png',
        text: '',
        speaker: null,
      ),
    ],
  );
}
