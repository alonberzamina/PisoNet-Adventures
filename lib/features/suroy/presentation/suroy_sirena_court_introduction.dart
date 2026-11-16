import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'suroy_ui.dart';
import '../../../app/mythic_ui.dart';

import '../domain/suroy_sirena_introduction_progress.dart';
import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;
import 'suroy_fog_of_war_overlay.dart';

/// Presentation-only pacing between the completed Siquijor hold and the
/// existing Sirena introduction. The destination checkpoint is already
/// durable before these stages begin, so resume enters the pending dialogue
/// directly instead of replaying a transient delay.
abstract final class SuroySirenaHoldTransitionTiming {
  static const settle = Duration(milliseconds: 1000);
  static const completion = Duration(milliseconds: 1500);
  static const letterbox = Duration(milliseconds: 700);
  static const quiet = Duration(milliseconds: 800);
  static const total = Duration(milliseconds: 4000);
}

enum SuroySirenaHoldTransitionStage {
  settling,
  completion,
  letterbox,
  quiet,
}

class SuroySirenaHoldCompletionTransition extends StatelessWidget {
  const SuroySirenaHoldCompletionTransition({
    super.key,
    required this.stage,
  });

  final SuroySirenaHoldTransitionStage stage;

  bool get _showsCompletion =>
      stage == SuroySirenaHoldTransitionStage.completion;

  bool get _showsLetterbox =>
      stage == SuroySirenaHoldTransitionStage.letterbox ||
      stage == SuroySirenaHoldTransitionStage.quiet;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Stack(
          key: const Key('k10622_sirena_hold_transition'),
          fit: StackFit.expand,
          children: <Widget>[
            const ModalBarrier(
              key: Key('k10622_sirena_hold_input_gate'),
              dismissible: false,
              color: Colors.transparent,
            ),
            if (_showsCompletion)
              Center(
                child: TweenAnimationBuilder<double>(
                  key: const Key('k10622_hold_complete_banner'),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: .96 + .04 * value,
                      child: child,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: SuroyUi.dialogueDecoration,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 18,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'HOLD THE GROUND',
                            style: TextStyle(
                              color: MythicColors.brassBright,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.2,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'COMPLETE',
                            style: TextStyle(fontFamily: 'Cinzel', 
                              color: MythicColors.ink,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_showsLetterbox)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Duration(
                  milliseconds: MediaQuery.of(context).disableAnimations
                      ? 0
                      : SuroySirenaHoldTransitionTiming
                          .letterbox.inMilliseconds,
                ),
                curve: Curves.easeInOutCubic,
                builder: (context, value, child) => LayoutBuilder(
                  builder: (context, constraints) {
                    final height =
                        SuroySirenaCinematicLetterbox.barHeightFor(
                      constraints.maxHeight,
                    ) * value;
                    return Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          height: height,
                          child: const ColoredBox(
                            key: Key('k10622_sirena_transition_top_bar'),
                            color: Colors.black,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: height,
                          child: const ColoredBox(
                            key: Key('k10622_sirena_transition_bottom_bar'),
                            color: Colors.black,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      );
}

/// Transparent input gate for the Court-native Sirena introduction.
///
/// The live Court owns every visible Being. Dialogue is painted separately at
/// its speaker's real hex; this layer only blocks combat and advances the
/// campaign cursor. It deliberately owns no portrait, panel, or combat state.
class SuroySirenaCourtIntroduction extends StatelessWidget {
  const SuroySirenaCourtIntroduction({
    super.key,
    required this.progress,
    required this.saving,
    required this.revealPlaying,
    required this.flashFloodPlaying,
    required this.error,
    required this.onAdvance,
  });

  final SuroySirenaIntroductionProgress progress;
  final bool saving;
  final bool revealPlaying;
  final bool flashFloodPlaying;
  final String? error;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Material(
          key: const Key('k10581_sirena_court_introduction'),
          color: Colors.transparent,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Semantics(
                button: true,
                label: progress.line ==
                        SuroySirenaIntroductionProgress.lineCount - 1
                    ? 'Begin Sirena battle'
                    : 'Continue Sirena dialogue',
                child: GestureDetector(
                  key: const Key('k10581_face_sirena'),
                  behavior: HitTestBehavior.opaque,
                  onTap: saving || revealPlaying || flashFloodPlaying
                      ? null
                      : onAdvance,
                  child: const SizedBox.expand(),
                ),
              ),
              if (error != null)
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 76),
                      child: DecoratedBox(
                        decoration: SuroyUi.dialogueDecoration,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          child: Text(
                            error!,
                            key: const Key('k10581_sirena_intro_error'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFFFFE1CF)),
                          ),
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

/// Court-native cinematic framing for the Sirena introduction.
///
/// These opaque bars replace the hidden gameplay HUD without cropping,
/// resizing, or replacing the live Court beneath them.
class SuroySirenaCinematicLetterbox extends StatelessWidget {
  const SuroySirenaCinematicLetterbox({super.key});

  static double barHeightFor(double height) =>
      (height * .115).clamp(52.0, 96.0).toDouble();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final barHeight = barHeightFor(constraints.maxHeight);
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: barHeight,
                  child: const ColoredBox(
                    key: Key('k10585_sirena_letterbox_top'),
                    color: Colors.black,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: barHeight,
                  child: const ColoredBox(
                    key: Key('k10585_sirena_letterbox_bottom'),
                    color: Colors.black,
                  ),
                ),
              ],
            );
          },
        ),
      );
}

/// Dialogue and flood presentation attached to the existing Court geometry.
/// It is mounted inside the Court world so every bubble follows its Being.
class SuroySirenaCourtDialogueOverlay extends StatelessWidget {
  const SuroySirenaCourtDialogueOverlay({
    super.key,
    required this.geometry,
    required this.progress,
    required this.allySpeakerHex,
    required this.sirenaHex,
    required this.saving,
    required this.flashFloodEnabled,
    required this.revealHexes,
    required this.revealPlaying,
    required this.revealSerial,
    required this.flashFloodPlaying,
    required this.flashFloodSerial,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final SuroySirenaIntroductionProgress progress;
  final int allySpeakerHex;
  final int sirenaHex;
  final bool saving;
  final bool flashFloodEnabled;
  final Set<int> revealHexes;
  final bool revealPlaying;
  final int revealSerial;
  final bool flashFloodPlaying;
  final int flashFloodSerial;

  static const speakers = <String>['ASWANG', 'SIRENA', 'ASWANG', 'SIRENA'];
  static const dialogue = <String>[
    'That voice… it is coming from the water.',
    'The tide told me you were coming.',
    'Stay close. Do not let her song divide us.',
    'Then come—and face the sea.',
  ];

  bool get _sirenaSpeaks => progress.line.isOdd;

  @override
  Widget build(BuildContext context) {
    if (revealPlaying || flashFloodPlaying) {
      final hardFlood = flashFloodPlaying;
      return RepaintBoundary(
        key: Key(hardFlood
            ? 'k10583_intro_flash_flood'
            : 'k10584_intro_water_reveal'),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<String>(hardFlood
              ? 'flash-$flashFloodSerial'
              : 'reveal-$revealSerial'),
          duration: Duration(
            milliseconds: MediaQuery.of(context).disableAnimations
                ? 180
                : hardFlood
                    ? 1380
                    : 1400,
          ),
          curve: Curves.easeInOutCubic,
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, value, child) => CustomPaint(
            painter: _SirenaIntroductionWaterRevealPainter(
              progress: value,
              polygons: geometry.polygons,
              originHex: sirenaHex,
              revealHexes: revealHexes,
              hardFlood: hardFlood,
            ),
          ),
        ),
      );
    }
    if (progress.acknowledged ||
        progress.line >= SuroySirenaIntroductionProgress.lineCount) {
      return const SizedBox.shrink();
    }

    final speakerHex = _sirenaSpeaks ? sirenaHex : allySpeakerHex;
    if (speakerHex < 0 ||
        speakerHex >= geometry.centers.length ||
        sirenaHex < 0 ||
        sirenaHex >= geometry.centers.length) {
      return const SizedBox.shrink();
    }
    final center = geometry.centers[speakerHex];
    final radius = geometry.radii[speakerHex];
    final accent = _sirenaSpeaks
        ? const Color(0xFF64E4EC)
        : const Color(0xFFE6C86E);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bubbleWidth =
            math.min(284.0, constraints.maxWidth - 20).toDouble();
        final placeAbove = center.dy > 154;
        final cinematicInset =
            SuroySirenaCinematicLetterbox.barHeightFor(constraints.maxHeight);
        final minimumTop = cinematicInset + 10;
        final maximumTop = math.max(
          minimumTop,
          constraints.maxHeight - cinematicInset - 164,
        );
        final left = (center.dx - bubbleWidth / 2)
            .clamp(10.0, constraints.maxWidth - bubbleWidth - 10)
            .toDouble();
        final proposedTop = placeAbove
            ? center.dy - radius - 126
            : center.dy + radius + 12;
        final top = proposedTop
            .clamp(minimumTop, maximumTop)
            .toDouble();

        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            _SirenaCourtSilhouette(
              center: geometry.centers[sirenaHex],
              radius: geometry.radii[sirenaHex],
            ),
            Positioned(
              left: center.dx - radius * 1.18,
              top: center.dy - radius * 1.18,
              width: radius * 2.36,
              height: radius * 2.36,
              child: DecoratedBox(
                key: const Key('k10583_sirena_speaker_pulse'),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      accent.withValues(alpha: .28),
                      accent.withValues(alpha: .06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: bubbleWidth,
              child: _SirenaBeingMessageBubble(
                speaker: speakers[progress.line],
                message: dialogue[progress.line],
                accent: accent,
                saving: saving,
                finalLine: progress.line ==
                    SuroySirenaIntroductionProgress.lineCount - 1,
                hardFloodOnContinue: flashFloodEnabled,
                tailBelow: placeAbove,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SirenaCourtSilhouette extends StatelessWidget {
  const _SirenaCourtSilhouette({
    required this.center,
    required this.radius,
  });

  final Offset center;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final width = radius * 2.2;
    final height = radius * 2.85;
    return Positioned(
      key: const Key('k10584_sirena_silhouette'),
      left: center.dx - width / 2,
      top: center.dy - height * .72,
      width: width,
      height: height,
      child: IgnorePointer(
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF31DDE7).withValues(alpha: .22),
                    blurRadius: radius * .55,
                    spreadRadius: radius * .08,
                  ),
                ],
              ),
              child: SizedBox(width: width * .5, height: height * .66),
            ),
            Opacity(
              opacity: .84,
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Color(0xFF061217),
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  'assets/beings/sirena_atlas/sirena_left_00.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SirenaBeingMessageBubble extends StatelessWidget {
  const _SirenaBeingMessageBubble({
    required this.speaker,
    required this.message,
    required this.accent,
    required this.saving,
    required this.finalLine,
    required this.hardFloodOnContinue,
    required this.tailBelow,
  });

  final String speaker;
  final String message;
  final Color accent;
  final bool saving;
  final bool finalLine;
  final bool hardFloodOnContinue;
  final bool tailBelow;

  @override
  Widget build(BuildContext context) {
    final bubble = DecoratedBox(
      key: const Key('k10583_sirena_being_message_bubble'),
      decoration: SuroyUi.dialogueDecoration,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              speaker,
              key: const Key('k10581_sirena_title'),
              style: TextStyle(
                color: accent,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message,
              key: const Key('k10583_sirena_dialogue'),
              style: const TextStyle(
                color: Color(0xFFF4FFFF),
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                saving
                    ? 'SAVING…'
                    : finalLine
                        ? hardFloodOnContinue
                            ? 'TAP TO CALL THE FLOOD'
                            : 'TAP TO REVEAL SIRENA'
                        : 'TAP TO CONTINUE',
                style: TextStyle(
                  color: accent.withValues(alpha: .92),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .8,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final tail = CustomPaint(
      size: const Size(28, 12),
      painter: _MessageBubbleTailPainter(
        color: const Color(0xF20A171B),
        border: accent,
        pointDown: tailBelow,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: tailBelow ? <Widget>[bubble, tail] : <Widget>[tail, bubble],
    );
  }
}

class _MessageBubbleTailPainter extends CustomPainter {
  const _MessageBubbleTailPainter({
    required this.color,
    required this.border,
    required this.pointDown,
  });

  final Color color;
  final Color border;
  final bool pointDown;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (pointDown) {
      path
        ..moveTo(2, 0)
        ..lineTo(size.width - 2, 0)
        ..lineTo(size.width / 2, size.height)
        ..close();
    } else {
      path
        ..moveTo(size.width / 2, 0)
        ..lineTo(size.width - 2, size.height)
        ..lineTo(2, size.height)
        ..close();
    }
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _MessageBubbleTailPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.border != border ||
      oldDelegate.pointDown != pointDown;
}

/// Removes fog in the same Hex-16-to-left wave as the water presentation.
/// The caller's exploration state remains untouched; the completed campaign
/// flag owns permanent post-introduction visibility.
class SuroySirenaFogRevealOverlay extends StatelessWidget {
  const SuroySirenaFogRevealOverlay({
    super.key,
    required this.hexes,
    required this.originHex,
    required this.revealHexes,
    required this.serial,
  });

  final List<SuroyFogMaskHex> hexes;
  final int originHex;
  final Set<int> revealHexes;
  final int serial;

  @override
  Widget build(BuildContext context) {
    if (originHex < 0 || originHex >= hexes.length) {
      return SuroyFogOfWarOverlay(hexes: hexes, terrainVeil: true);
    }
    final originX = hexes[originHex].center.dx;
    final leftEdge = revealHexes
        .where((hex) => hex >= 0 && hex < hexes.length)
        .map((hex) => hexes[hex].center.dx)
        .fold<double>(
          originX,
          (left, value) => math.min(left, value).toDouble(),
        );
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(serial),
      duration: Duration(
        milliseconds: MediaQuery.of(context).disableAnimations ? 180 : 1400,
      ),
      curve: Curves.easeInOutCubic,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, progress, child) {
        final edge = originX - (originX - leftEdge) * progress;
        return SuroyFogOfWarOverlay(
          key: const Key('k10584_sirena_fog_reveal'),
          terrainVeil: true,
          hexes: <SuroyFogMaskHex>[
            for (var hex = 0; hex < hexes.length; hex++)
              if (revealHexes.contains(hex) &&
                  hexes[hex].center.dx >= edge - .5 &&
                  hexes[hex].center.dx <= originX + .5)
                SuroyFogMaskHex(
                  center: hexes[hex].center,
                  radius: hexes[hex].radius,
                  polygon: hexes[hex].polygon,
                  discovered: true,
                  visibleNow: true,
                  accessible: hexes[hex].accessible,
                )
              else
                hexes[hex],
          ],
        );
      },
    );
  }
}

class _SirenaIntroductionWaterRevealPainter extends CustomPainter {
  const _SirenaIntroductionWaterRevealPainter({
    required this.progress,
    required this.polygons,
    required this.originHex,
    required this.revealHexes,
    required this.hardFlood,
  });

  final double progress;
  final List<List<Offset>> polygons;
  final int originHex;
  final Set<int> revealHexes;
  final bool hardFlood;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || originHex < 0 || originHex >= polygons.length) return;
    final originPolygon = polygons[originHex];
    if (originPolygon.isEmpty) return;
    final originX = originPolygon.fold<double>(0, (sum, p) => sum + p.dx) /
        originPolygon.length;
    var leftEdge = originX;
    for (final hex in revealHexes) {
      if (hex < 0 || hex >= polygons.length || polygons[hex].isEmpty) continue;
      final centerX = polygons[hex].fold<double>(0, (sum, p) => sum + p.dx) /
          polygons[hex].length;
      leftEdge = math.min(leftEdge, centerX).toDouble();
    }
    final leadingEdge = originX - (originX - leftEdge) * progress;
    for (var hex = 0; hex < polygons.length; hex++) {
      if (!revealHexes.contains(hex)) continue;
      final polygon = polygons[hex];
      if (polygon.isEmpty) continue;
      final centerX = polygon.fold<double>(0, (sum, p) => sum + p.dx) /
          polygon.length;
      final arrival = ((centerX - leadingEdge) / (size.width * .12) + .25)
          .clamp(0.0, 1.0)
          .toDouble();
      final release =
          ((progress - .72) / .28).clamp(0.0, 1.0).toDouble();
      final alpha =
          ((hardFlood ? .66 : .42) * arrival * (1 - release))
              .clamp(0.0, hardFlood ? .66 : .42)
              .toDouble();
      if (alpha <= 0) continue;
      final path = Path()..addPolygon(polygon, true);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF28DCE5).withValues(alpha: alpha),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = hardFlood ? 3.2 : 2.0
          ..color = const Color(0xFFB9FFFF).withValues(
            alpha: (alpha * 1.45).clamp(0.0, 1.0).toDouble(),
          ),
      );
    }

    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = hardFlood ? 5 : 3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFB9FFFF).withValues(
        alpha: ((hardFlood ? .90 : .62) * math.sin(progress * math.pi))
            .clamp(0.0, 1.0)
            .toDouble(),
      );
    for (var row = 0; row < 3; row++) {
      final path = Path();
      final baseY = size.height * (.30 + row * .22);
      var firstPoint = true;
      for (var x = leadingEdge; x <= originX; x += 14) {
        final y = baseY + math.sin((x / 48) - progress * math.pi * 4) * 8;
        if (firstPoint) {
          path.moveTo(x, y);
          firstPoint = false;
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(
    covariant _SirenaIntroductionWaterRevealPainter oldDelegate,
  ) =>
      oldDelegate.progress != progress ||
      oldDelegate.polygons != polygons ||
      oldDelegate.originHex != originHex ||
      oldDelegate.revealHexes != revealHexes ||
      oldDelegate.hardFlood != hardFlood;
}
