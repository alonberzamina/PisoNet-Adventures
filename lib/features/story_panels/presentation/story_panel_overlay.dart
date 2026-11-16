import 'package:flutter/material.dart';

import '../domain/story_panel_sequence.dart';

class StoryPanelOverlay extends StatelessWidget {
  const StoryPanelOverlay({
    super.key,
    required this.state,
    required this.onAdvance,
    required this.onSkip,
  });

  final StoryPanelSequenceState state;
  final VoidCallback onAdvance;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final frame = state.currentFrame;
    final blocking = state.sequence.blocking;

    final panel = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 760,
          maxHeight: 680,
        ),
        child: Material(
          key: const Key('m22_story_panel'),
          elevation: 14,
          color: const Color(0xFF0D1417),
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        frame.artworkAsset,
                        fit: BoxFit.cover,
                      ),
                      if (frame.caption != null)
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            margin: const EdgeInsets.all(12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC0A0E10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              frame.caption!,
                              style: const TextStyle(
                                color: Color(0xFFFFE4A3),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                color: const Color(0xFF111A1D),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (frame.speaker != null) ...[
                      Text(
                        frame.speaker!,
                        key: const Key('m22_story_panel_speaker'),
                        style: const TextStyle(
                          color: Color(0xFFFFD86B),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .7,
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                    Text(
                      frame.text,
                      key: const Key('m22_story_panel_text'),
                      style: const TextStyle(
                        color: Color(0xFFE5E8E5),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '${state.frameIndex + 1}/${state.sequence.frames.length}',
                          style: const TextStyle(
                            color: Color(0xFF8E9B98),
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        if (frame.allowSkip &&
                            state.sequence.frames.length > 1)
                          TextButton(
                            key: const Key('m22_story_panel_skip'),
                            onPressed: onSkip,
                            child: const Text('SKIP'),
                          ),
                        FilledButton(
                          key: const Key('m22_story_panel_continue'),
                          onPressed: onAdvance,
                          child: Text(
                            state.hasNext ? 'CONTINUE' : 'RETURN',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!blocking) {
      return IgnorePointer(
        ignoring: false,
        child: Align(
          alignment: Alignment.center,
          child: FractionallySizedBox(
            widthFactor: .66,
            child: panel,
          ),
        ),
      );
    }

    return Material(
      key: const Key('m22_story_panel_blocker'),
      color: frame.dimBackground
          ? const Color(0xB3000000)
          : Colors.transparent,
      child: SafeArea(
        minimum: const EdgeInsets.all(18),
        child: panel,
      ),
    );
  }
}
