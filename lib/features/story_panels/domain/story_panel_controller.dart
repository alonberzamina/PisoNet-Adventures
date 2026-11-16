import '../domain/story_panel_sequence.dart';

class StoryPanelController {
  StoryPanelSequenceState? _state;

  StoryPanelSequenceState? get state => _state;

  bool get active => _state != null && !_state!.completed;

  void start(StoryPanelSequence sequence) {
    _state = StoryPanelSequenceState(sequence: sequence);
  }

  void advance() {
    final current = _state;
    if (current == null) return;
    _state = current.advance();
  }

  void skip() {
    final current = _state;
    if (current == null) return;
    if (!current.currentFrame.allowSkip) return;
    _state = current.skip();
  }

  void dismiss() {
    _state = null;
  }
}
