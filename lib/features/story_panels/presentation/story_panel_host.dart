import 'package:flutter/material.dart';

import '../domain/story_panel_controller.dart';
import 'story_panel_overlay.dart';

class StoryPanelHost extends StatefulWidget {
  const StoryPanelHost({
    super.key,
    required this.child,
    required this.controller,
  });

  final Widget child;
  final StoryPanelController controller;

  @override
  State<StoryPanelHost> createState() => _StoryPanelHostState();
}

class _StoryPanelHostState extends State<StoryPanelHost> {
  void _advance() {
    setState(widget.controller.advance);
    if (widget.controller.state?.completed ?? false) {
      setState(widget.controller.dismiss);
    }
  }

  void _skip() {
    setState(widget.controller.skip);
    if (widget.controller.state?.completed ?? false) {
      setState(widget.controller.dismiss);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (state != null && !state.completed)
          StoryPanelOverlay(
            state: state,
            onAdvance: _advance,
            onSkip: _skip,
          ),
      ],
    );
  }
}
