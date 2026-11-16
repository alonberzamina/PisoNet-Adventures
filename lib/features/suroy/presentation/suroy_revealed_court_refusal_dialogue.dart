import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'suroy_ui.dart';
import '../../../app/mythic_ui.dart';

import '../domain/suroy_revealed_court_refusal_progress.dart';
import '../domain/suroy_kaptan_tribute_farewell_progress.dart';
import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;

/// Full-screen input gate for the Court-only K.10.70 conversation.
class SuroyRevealedCourtRefusalFrame extends StatelessWidget {
  const SuroyRevealedCourtRefusalFrame({
    super.key,
    required this.progress,
    required this.saving,
    required this.onContinue,
    this.error,
  });

  final SuroyRevealedCourtRefusalProgress progress;
  final bool saving;
  final VoidCallback onContinue;
  final String? error;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Material(
          key: const Key('k1070_revealed_court_refusal_frame'),
          color: Colors.transparent,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Semantics(
                button: true,
                label: progress.line ==
                        SuroyRevealedCourtRefusalProgress.lineCount - 1
                    ? 'Finish the revealed Court conversation'
                    : 'Continue the revealed Court conversation',
                child: GestureDetector(
                  key: const Key('k1070_refusal_continue'),
                  behavior: HitTestBehavior.opaque,
                  onTap: saving ? null : onContinue,
                  child: const SizedBox.expand(),
                ),
              ),
              if (error != null)
                SafeArea(
                  child: Align(
                    alignment: Alignment.center,
                    child: DecoratedBox(
                      decoration: SuroyUi.dialogueDecoration,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          error!,
                          key: const Key('k1070_refusal_error'),
                          style: const TextStyle(color: Color(0xFFFFE1CF)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}

class SuroyRevealedCourtRefusalLetterbox extends StatelessWidget {
  const SuroyRevealedCourtRefusalLetterbox({
    super.key,
    this.showBattleTray = false,
  });

  final bool showBattleTray;

  static double barHeightFor(double height) =>
      (height * .115).clamp(52.0, 96.0).toDouble();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = barHeightFor(constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: height,
                  child: const ColoredBox(
                    key: Key('k1070_refusal_letterbox_top'),
                    color: Colors.black,
                  ),
                ),
                if (!showBattleTray) Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: height,
                  child: const ColoredBox(
                    key: Key('k1070_refusal_letterbox_bottom'),
                    color: Colors.black,
                  ),
                ),
              ],
            );
          },
        ),
      );
}

/// Dialogue bubbles over the actual revealed Court and allied bodies.
class SuroyRevealedCourtRefusalOverlay extends StatelessWidget {
  const SuroyRevealedCourtRefusalOverlay({
    super.key,
    required this.geometry,
    required this.progress,
    required this.aswangHex,
    required this.tikbalangHex,
    required this.duwendeHex,
    required this.saving,
    this.showBattleTray = false,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final SuroyRevealedCourtRefusalProgress progress;
  final int aswangHex;
  final int tikbalangHex;
  final int duwendeHex;
  final bool saving;
  final bool showBattleTray;

  double bottomInsetFor(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bar = SuroyRevealedCourtRefusalLetterbox.barHeightFor(size.height);
    if (!showBattleTray) return bar + 18;
    final shortest = math.min(size.width, size.height);
    final baseScale = ((shortest - 420) / 620 + 1.0)
        .clamp(1.0, 1.45)
        .toDouble();
    final coinScale = baseScale * (shortest >= 650 ? 1.45 : 1.0);
    return math.max(bar, 14 + 68 * coinScale) + 18;
  }

  static const speakers = <String>[
    'NANAI',
    'BOY',
    'NANAI',
    'BOY',
    'NANAI',
    'BOY',
    'ASWANG',
    'TIKBALANG',
    'DUWENDE',
    'BOY',
  ];

  static const dialogue = <String>[
    'The Gold Kaptan Coin can call the ruler of the storm—but the coin alone cannot complete the Tribute.',
    'What else does it need?',
    'Kaptan’s call must be carried by three manifested Beings.',
    'Aswang, Tikbalang, and Duwende… You want me to offer them?',
    'The choice belongs to them—and to you.',
    'No. I won’t sacrifice my friends to summon Kaptan.',
    'You are not giving us away. We are choosing to stand with you.',
    'We survived because none of us stood alone.',
    'Do not silence our choice because you are afraid for us.',
    'I can’t do it. I can’t offer the three of you.',
  ];

  static const nanaiPortraitAsset =
      'assets/ui/mockup_graphics/suroy_k70_nanai_closeup.png';
  static const boyPortraitAsset =
      'assets/ui/mockup_graphics/suroy_k70_boy_closeup.png';

  static String? portraitForLine(int line) => switch (speakers[line]) {
        'NANAI' => nanaiPortraitAsset,
        'BOY' => boyPortraitAsset,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    if (progress.complete || progress.line >= dialogue.length) {
      return const SizedBox.shrink();
    }
    final line = progress.line;
    final speakerHex = switch (line) {
      6 => aswangHex,
      7 => tikbalangHex,
      8 => duwendeHex,
      _ => null,
    };
    final accent = switch (line) {
      0 || 2 || 4 => const Color(0xFF8FE7B2),
      6 => const Color(0xFFE6C86E),
      7 => const Color(0xFFE19A5A),
      8 => const Color(0xFF9AD56F),
      _ => const Color(0xFF84CFEA),
    };
    if (speakerHex == null) {
      return Align(
        alignment: speakers[line] == 'NANAI'
            ? Alignment.topCenter
            : Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            SuroyRevealedCourtRefusalLetterbox.barHeightFor(
                  MediaQuery.sizeOf(context).height,
                ) +
                18,
            18,
            bottomInsetFor(context),
          ),
          child: _RefusalDialogueCard(
            speaker: speakers[line],
            message: dialogue[line],
            accent: accent,
            saving: saving,
            portraitAsset: portraitForLine(line),
          ),
        ),
      );
    }
    if (speakerHex < 0 || speakerHex >= geometry.centers.length) {
      return const SizedBox.shrink();
    }
    final center = geometry.centers[speakerHex];
    final radius = geometry.radii[speakerHex];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(340.0, constraints.maxWidth - 20).toDouble();
        final topInset = SuroyRevealedCourtRefusalLetterbox.barHeightFor(
          constraints.maxHeight,
        );
        final bottomInset = bottomInsetFor(context);
        final left = (center.dx - width / 2)
            .clamp(10.0, constraints.maxWidth - width - 10)
            .toDouble();
        final proposedTop = center.dy > constraints.maxHeight * .5
            ? center.dy - radius - 148
            : center.dy + radius + 12;
        final top = proposedTop
            .clamp(topInset + 10, constraints.maxHeight - bottomInset - 170)
            .toDouble();
        return Stack(
          children: <Widget>[
            Positioned(
              left: center.dx - radius * 1.2,
              top: center.dy - radius * 1.2,
              width: radius * 2.4,
              height: radius * 2.4,
              child: DecoratedBox(
                key: const Key('k1070_refusal_speaker_pulse'),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      accent.withValues(alpha: .27),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: width,
              child: _RefusalDialogueCard(
                speaker: speakers[line],
                message: dialogue[line],
                accent: accent,
                saving: saving,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The trio speak from their saved Court hexes after the commit has removed
/// their gameplay bodies. The Boy replies from the established lower card.
class SuroyKaptanTributeFarewellOverlay extends StatelessWidget {
  const SuroyKaptanTributeFarewellOverlay({
    super.key,
    required this.geometry,
    required this.progress,
    required this.saving,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final SuroyKaptanTributeFarewellProgress progress;
  final bool saving;

  static const speakers = <String>['DUWENDE', 'TIKBALANG', 'ASWANG', 'BOY'];
  static const dialogue = <String>[
    'We’re with you, Boy. Keep going.',
    'Stand your ground. You are worthy!',
    'Now trust us. I love you!',
    'I hear you. Thank you.',
  ];

  @override
  Widget build(BuildContext context) {
    if (!progress.pending) return const SizedBox.shrink();
    final line = progress.line;
    final accent = switch (line) {
      0 => const Color(0xFF9AD56F),
      1 => const Color(0xFFE19A5A),
      2 => const Color(0xFFE6C86E),
      _ => const Color(0xFF84CFEA),
    };
    if (line == 3) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18,
            SuroyRevealedCourtRefusalLetterbox.barHeightFor(
              MediaQuery.sizeOf(context).height) + 18),
          child: _RefusalDialogueCard(
            speaker: speakers[line], message: dialogue[line],
            accent: accent, saving: saving,
            portraitAsset: SuroyRevealedCourtRefusalOverlay.boyPortraitAsset,
          ),
        ),
      );
    }
    final hex = switch (line) {
      0 => progress.duwendeHex,
      1 => progress.tikbalangHex,
      _ => progress.aswangHex,
    };
    if (hex < 0 || hex >= geometry.centers.length) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(builder: (context, constraints) {
      final center = geometry.centers[hex];
      final radius = geometry.radii[hex];
      final width = math.min(340.0, constraints.maxWidth - 20).toDouble();
      final left = (center.dx - width / 2)
          .clamp(10.0, constraints.maxWidth - width - 10).toDouble();
      final top = (center.dy > constraints.maxHeight * .5
              ? center.dy - radius - 150 : center.dy + radius + 12)
          .clamp(80.0, math.max(80.0, constraints.maxHeight - 170)).toDouble();
      return Stack(fit: StackFit.expand, children: <Widget>[
        Positioned(
          left: left, top: top, width: width,
          child: _RefusalDialogueCard(
            speaker: speakers[line], message: dialogue[line],
            accent: accent, saving: saving,
          ),
        ),
      ]);
    });
  }
}

class _RefusalDialogueCard extends StatelessWidget {
  const _RefusalDialogueCard({
    required this.speaker,
    required this.message,
    required this.accent,
    required this.saving,
    this.portraitAsset,
  });

  final String speaker;
  final String message;
  final Color accent;
  final bool saving;
  final String? portraitAsset;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: DecoratedBox(
          key: const Key('k1070_refusal_dialogue'),
          decoration: SuroyUi.dialogueDecoration,
          child: LayoutBuilder(builder: (context, constraints) {
            final portraitWidth = constraints.maxWidth < 330 ? 56.0 : 68.0;
            final content = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  speaker,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    color: MythicColors.ink,
                    fontSize: 15,
                    height: 1.28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    saving ? 'SAVING...' : 'TAP TO CONTINUE',
                    style: TextStyle(
                      color: accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ],
            );
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
              child: portraitAsset == null
                  ? content
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (speaker == 'NANAI') ...<Widget>[
                          _RefusalSpeakerPortrait(
                            asset: portraitAsset!,
                            speaker: speaker,
                            accent: accent,
                            width: portraitWidth,
                          ),
                          const SizedBox(width: 11),
                        ],
                        Expanded(child: content),
                        if (speaker == 'BOY') ...<Widget>[
                          const SizedBox(width: 11),
                          _RefusalSpeakerPortrait(
                            asset: portraitAsset!,
                            speaker: speaker,
                            accent: accent,
                            width: portraitWidth,
                          ),
                        ],
                      ],
                    ),
            );
          }),
        ),
      );
}

class _RefusalSpeakerPortrait extends StatelessWidget {
  const _RefusalSpeakerPortrait({
    required this.asset,
    required this.speaker,
    required this.accent,
    required this.width,
  });

  final String asset;
  final String speaker;
  final Color accent;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: width * 1.28,
        decoration: SuroyUi.dialogueDecoration,
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          gaplessPlayback: true,
          semanticLabel: '$speaker portrait',
        ),
      );
}
