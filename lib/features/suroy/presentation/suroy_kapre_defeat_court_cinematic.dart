import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'suroy_ui.dart';
import '../../../app/mythic_ui.dart';

import '../domain/suroy_kapre_defeat_progress.dart';
import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;

/// Full-screen input gate for the Court-native Kapre defeat one-shot.
class SuroyKapreDefeatCourtCinematic extends StatelessWidget {
  const SuroyKapreDefeatCourtCinematic({
    super.key,
    required this.progress,
    required this.saving,
    required this.defeatPlaying,
    required this.error,
    required this.onAdvance,
  });

  final SuroyKapreDefeatProgress progress;
  final bool saving;
  final bool defeatPlaying;
  final String? error;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Material(
          key: const Key('k1061_kapre_defeat_court_cinematic'),
          color: Colors.transparent,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Semantics(
                button: true,
                label: progress.ambushArmed
                    ? 'Replay the Kapre water-blast ambush'
                    : progress.line ==
                            SuroyKapreDefeatProgress.lineCount - 1
                        ? 'Finish the apparent victory'
                        : 'Continue the post-Sirena dialogue',
                child: GestureDetector(
                  key: const Key('k1061_kapre_defeat_continue'),
                  behavior: HitTestBehavior.opaque,
                  onTap: saving || defeatPlaying ? null : onAdvance,
                  child: const SizedBox.expand(),
                ),
              ),
              if (error != null)
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 78),
                      child: DecoratedBox(
                        decoration: SuroyUi.dialogueDecoration,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          child: Text(
                            error!,
                            key: const Key('k1061_kapre_defeat_error'),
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

class SuroyKapreDefeatCinematicLetterbox extends StatelessWidget {
  const SuroyKapreDefeatCinematicLetterbox({super.key});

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
                    key: Key('k1061_kapre_letterbox_top'),
                    color: Colors.black,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: height,
                  child: const ColoredBox(
                    key: Key('k1061_kapre_letterbox_bottom'),
                    color: Colors.black,
                  ),
                ),
              ],
            );
          },
        ),
      );
}

/// Shared timing for the enhanced Kapre water impact presentation.
abstract final class SuroyKapreImpactPresentation {
  static const Duration duration = Duration(milliseconds: 2800);
  static const Duration reducedDuration = Duration(milliseconds: 650);
  static const Duration aftermathDuration = Duration(milliseconds: 1850);
  static const Duration reducedAftermathDuration = Duration(milliseconds: 650);

  static Duration blastDurationFor(bool reduceMotion) =>
      reduceMotion ? reducedDuration : duration;

  static Duration aftermathDurationFor(bool reduceMotion) =>
      reduceMotion ? reducedAftermathDuration : aftermathDuration;
}

/// Camera-bound false victory and the presentation-only corrupted water blast.
class SuroyKapreDefeatCourtDialogueOverlay extends StatelessWidget {
  const SuroyKapreDefeatCourtDialogueOverlay({
    super.key,
    required this.geometry,
    required this.progress,
    required this.kapreHex,
    required this.aswangHex,
    required this.tikbalangHex,
    required this.duwendeHex,
    required this.saving,
    required this.defeatPlaying,
    required this.waterBlastPlaying,
    required this.defeatSerial,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final SuroyKapreDefeatProgress progress;
  final int kapreHex;
  final int aswangHex;
  final int tikbalangHex;
  final int duwendeHex;
  final bool saving;
  final bool defeatPlaying;
  final bool waterBlastPlaying;
  final int defeatSerial;

  static const speakers = <String>[
    'KAPRE',
    'BOY',
    'ASWANG',
    'TIKBALANG',
    'DUWENDE',
    'KAPRE',
  ];
  static const dialogue = <String>[
    'Ha! We held the Court! Siquijor still stands!',
    'Is it really over?',
    'Sirena is gone. The GABA are breaking.',
    'You held us together, Kapre.',
    'Then we can finally go home.',
    'Aye. We are going home together.',
  ];

  @override
  Widget build(BuildContext context) {
    if (kapreHex < 0 || kapreHex >= geometry.centers.length) {
      return const SizedBox.shrink();
    }
    if (waterBlastPlaying) {
      return RepaintBoundary(
        key: const Key('k10611_kapre_waterblast'),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<int>(defeatSerial),
          duration: Duration(
            milliseconds: MediaQuery.of(context).disableAnimations
                ? SuroyKapreImpactPresentation.reducedDuration.inMilliseconds
                : SuroyKapreImpactPresentation.duration.inMilliseconds,
          ),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, value, child) => Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _KapreGabaWaterBlastPainter(
                    center: geometry.centers[kapreHex],
                    radius: geometry.radii[kapreHex],
                    progress: value,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (defeatPlaying && progress.ambushArmed) {
      return RepaintBoundary(
        key: const Key('k10611_kapre_gaba_aura_gathering'),
        child: TweenAnimationBuilder<double>(
          key: ValueKey<String>('gather-$defeatSerial'),
          duration: Duration(
            milliseconds:
                MediaQuery.of(context).disableAnimations ? 450 : 1700,
          ),
          tween: Tween<double>(begin: 0, end: 1),
          builder: (context, value, child) => CustomPaint(
            painter: _KapreGabaAuraGatherPainter(progress: value),
          ),
        ),
      );
    }
    if (defeatPlaying && progress.complete) {
      return TweenAnimationBuilder<double>(
        key: ValueKey<String>('aftermath-$defeatSerial'),
        duration: SuroyKapreImpactPresentation.aftermathDurationFor(
          MediaQuery.of(context).disableAnimations,
        ),
        tween: Tween<double>(begin: 0, end: 1),
        builder: (context, value, child) => Stack(
          key: const Key('k10612_kapre_impact_aftermath'),
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              key: const Key('k10612_kapre_impact_mist'),
              painter: _KapreImpactAftermathPainter(
                center: geometry.centers[kapreHex],
                radius: geometry.radii[kapreHex],
                progress: value,
              ),
            ),
            _BoyAftermathBubble(
              bottomInset: SuroyKapreDefeatCinematicLetterbox.barHeightFor(
                MediaQuery.sizeOf(context).height,
              ),
            ),
          ],
        ),
      );
    }
    if (!progress.showingDialogue) return const SizedBox.shrink();

    final speakerHex = switch (progress.line) {
      0 => kapreHex,
      5 => kapreHex,
      2 => aswangHex,
      3 => tikbalangHex,
      4 => duwendeHex,
      _ => null,
    };
    if (speakerHex == null) {
      return _BoyDialogueBubble(
        message: dialogue[progress.line],
        saving: saving,
        bottomInset: SuroyKapreDefeatCinematicLetterbox.barHeightFor(
          MediaQuery.sizeOf(context).height,
        ),
      );
    }
    if (speakerHex < 0 || speakerHex >= geometry.centers.length) {
      return const SizedBox.shrink();
    }
    final center = geometry.centers[speakerHex];
    final radius = geometry.radii[speakerHex];
    final accent = switch (progress.line) {
      2 => const Color(0xFFE6C86E),
      3 => const Color(0xFFE19A5A),
      4 => const Color(0xFF9AD56F),
      _ => const Color(0xFF72C982),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(292.0, constraints.maxWidth - 20).toDouble();
        final inset = SuroyKapreDefeatCinematicLetterbox.barHeightFor(
          constraints.maxHeight,
        );
        final left = (center.dx - width / 2)
            .clamp(10.0, constraints.maxWidth - width - 10)
            .toDouble();
        final proposedTop = center.dy > constraints.maxHeight * .5
            ? center.dy - radius - 132
            : center.dy + radius + 12;
        final top = proposedTop
            .clamp(inset + 10, constraints.maxHeight - inset - 158)
            .toDouble();
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              left: center.dx - radius * 1.2,
              top: center.dy - radius * 1.2,
              width: radius * 2.4,
              height: radius * 2.4,
              child: DecoratedBox(
                key: const Key('k1061_kapre_speaker_pulse'),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      accent.withValues(alpha: .26),
                      accent.withValues(alpha: .05),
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
              child: DecoratedBox(
                decoration: SuroyUi.dialogueDecoration,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 11, 15, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        speakers[progress.line],
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dialogue[progress.line],
                        key: const Key('k1061_kapre_dialogue'),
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
                          saving ? 'SAVING…' : 'TAP TO CONTINUE',
                          style: TextStyle(
                            color: accent.withValues(alpha: .9),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BoyDialogueBubble extends StatelessWidget {
  const _BoyDialogueBubble({
    required this.message,
    required this.saving,
    required this.bottomInset,
  });

  final String message;
  final bool saving;
  final double bottomInset;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, bottomInset + 18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: DecoratedBox(
              key: const Key('k10611_boy_dialogue'),
              decoration: SuroyUi.dialogueDecoration,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 11, 15, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'BOY',
                      style: TextStyle(
                        color: Color(0xFF84CFEA),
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
                        saving ? 'SAVING…' : 'TAP TO CONTINUE',
                        style: const TextStyle(
                          color: Color(0xFF84CFEA),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _BoyAftermathBubble extends StatelessWidget {
  const _BoyAftermathBubble({required this.bottomInset});

  final double bottomInset;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset + 18),
          child: DecoratedBox(
            key: const Key('k10611_boy_kapre_aftermath'),
            decoration: SuroyUi.dialogueDecoration,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 22, vertical: 11),
              child: Text(
                'BOY: Kapre!',
                style: TextStyle(
                  color: MythicColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      );
}

class _KapreGabaAuraGatherPainter extends CustomPainter {
  const _KapreGabaAuraGatherPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final pulse = .60 + .40 * math.sin(progress * math.pi * 5).abs();
    final center = Offset(size.width * .97, size.height * .50);
    final radius = math.min(size.width, size.height) * (.13 + .18 * eased);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.black.withValues(alpha: .24 * eased),
    );

    final drawIn = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var stream = 0; stream < 18; stream++) {
      final lane = (stream + .5) / 18;
      final start = Offset(
        size.width * (.25 + .48 * ((stream * 7) % 17) / 17),
        size.height * lane,
      );
      final endAngle = progress * math.pi * 3 + stream * .63;
      final end = center +
          Offset(math.cos(endAngle), math.sin(endAngle)) * radius * .34;
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(
          size.width * .80,
          center.dy + math.sin(stream * 1.7) * radius,
          end.dx,
          end.dy,
        );
      drawIn.color = (stream.isEven
              ? const Color(0xFF55DCE9)
              : const Color(0xFFE6435A))
          .withValues(alpha: (.12 + .30 * eased) * pulse);
      canvas.drawPath(path, drawIn);
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFF5B6F).withValues(alpha: .84 * pulse),
            const Color(0xFFD52F4B).withValues(alpha: .78 * pulse),
            const Color(0xFF5C1B75).withValues(alpha: .72 * pulse),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)
      ..color = const Color(0xFFFF6A78).withValues(alpha: .85 * pulse);
    for (var ring = 0; ring < 5; ring++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * (.46 + ring * .16)),
        progress * math.pi * (2.5 + ring * .2) + ring,
        math.pi * (.55 + ring * .10),
        false,
        rim,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _KapreGabaAuraGatherPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// The established Bakunawa blast used against Kapre, with an optional Court
/// source for subsequent encounters. The impact, spray, aura and palette are
/// painted by the same implementation in both scenes.
class SuroyGabaWaterBlastEffect extends StatelessWidget {
  const SuroyGabaWaterBlastEffect({super.key, required this.center,
      required this.radius, required this.progress, this.source});

  final Offset center;
  final double radius;
  final double progress;
  final Offset? source;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _KapreGabaWaterBlastPainter(
      center: center, radius: radius, progress: progress,
      sourceOverride: source,
    ),
  );
}

class _KapreGabaWaterBlastPainter extends CustomPainter {
  const _KapreGabaWaterBlastPainter({
    required this.center,
    required this.radius,
    required this.progress,
    this.sourceOverride,
  });

  final Offset center;
  final double radius;
  final double progress;
  final Offset? sourceOverride;

  @override
  void paint(Canvas canvas, Size size) {
    final travel = Curves.easeInOutCubic.transform(
      (progress / .58).clamp(0.0, 1.0).toDouble(),
    );
    final source = sourceOverride ?? Offset(size.width + radius * 2.8, center.dy);
    final head = Offset.lerp(source, center, travel)!;
    final arrival = (progress / .18).clamp(0.0, 1.0).toDouble();
    final fade = progress < .82
        ? 1.0
        : (1 - (progress - .82) / .18).clamp(0.0, 1.0).toDouble();
    final intensity = Curves.easeOut.transform(arrival) * fade;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color =
            const Color(0xFF07131A).withValues(alpha: .30 * intensity),
    );
    final outerAura = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(32.0, radius * 2.25)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF5D1B73).withValues(alpha: .78 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final redAura = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(26.0, radius * 1.86)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFD93651).withValues(alpha: .86 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    final water = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(22.0, radius * 1.48)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF35DCEB).withValues(alpha: .96 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(8.0, radius * .42)
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFE6FFFF).withValues(alpha: .98 * intensity);
    canvas.drawLine(source, head, outerAura);
    canvas.drawLine(source, head, redAura);
    canvas.drawLine(source, head, water);
    canvas.drawLine(source, head, core);

    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFCBFFFF).withValues(alpha: .88 * intensity);
    for (var band = -5; band <= 5; band++) {
      final path = Path()..moveTo(source.dx, source.dy + band * radius * .13);
      const segments = 36;
      for (var index = 1; index <= segments; index++) {
        final t = index / segments;
        final point = Offset.lerp(source, head, t)!;
        path.lineTo(
          point.dx,
          point.dy +
              band * radius * .13 +
              math.sin(t * math.pi * 10 - progress * 24 + band) *
                  radius * .12,
        );
      }
      canvas.drawPath(path, wavePaint);
    }

    final wall = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(7.0, radius * .34)
      ..color = const Color(0xFFBFFFFF).withValues(alpha: .9 * intensity);
    canvas.drawArc(
      Rect.fromCenter(
        center: head,
        width: radius * 2.6,
        height: radius * 2.15,
      ),
      -math.pi / 2,
      math.pi,
      false,
      wall,
    );

    final impact = ((progress - .56) / .44).clamp(0.0, 1.0).toDouble();
    if (impact <= 0) return;
    final flash = math.sin(
      (impact / .34).clamp(0.0, 1.0).toDouble() * math.pi,
    );
    canvas.drawCircle(
      center,
      radius * (1.15 + flash * 1.5),
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            Colors.white.withValues(alpha: .95 * flash),
            const Color(0xFF8EFFFF).withValues(alpha: .78 * flash),
            const Color(0xFFD93651).withValues(alpha: .46 * flash),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: center, radius: radius * 2.7),
        ),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: .22 * flash),
    );
    final burst = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(5.0, radius * .20)
      ..color = const Color(0xFFD9FFFF).withValues(alpha: 1 - impact);
    for (var ring = 0; ring < 3; ring++) {
      final ringProgress = (impact - ring * .08).clamp(0.0, 1.0).toDouble();
      canvas.drawCircle(
        center,
        radius * (.75 + ringProgress * (3.4 + ring * .55)),
        burst..color = const Color(0xFFD9FFFF).withValues(
              alpha: (1 - ringProgress) * (.92 - ring * .16),
            ),
      );
    }
    final gabaBurst = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3.0, radius * .14)
      ..color = const Color(0xFFE6435A).withValues(alpha: 1 - impact);
    for (var index = 0; index < 18; index++) {
      final angle = index * math.pi / 9;
      final start = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final end = center +
          Offset(math.cos(angle), math.sin(angle)) *
              radius * (1.6 + impact * 4.2);
      canvas.drawLine(start, end, gabaBurst);
    }

    final spray = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2.0, radius * .08)
      ..color = const Color(0xFFC9FFFF).withValues(alpha: 1 - impact * .78);
    for (var drop = 0; drop < 28; drop++) {
      final angle = -math.pi * .72 + drop * math.pi * 1.44 / 27;
      final distance = radius * (1.1 + impact * (2.2 + (drop % 5) * .34));
      final start = center +
          Offset(math.cos(angle), math.sin(angle)) * radius * .72;
      final end = center +
          Offset(math.cos(angle), math.sin(angle)) * distance;
      canvas.drawLine(start, end, spray);
    }
  }

  @override
  bool shouldRepaint(covariant _KapreGabaWaterBlastPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.center != center ||
      oldDelegate.radius != radius ||
      oldDelegate.sourceOverride != sourceOverride;
}

class _KapreImpactAftermathPainter extends CustomPainter {
  const _KapreImpactAftermathPainter({
    required this.center,
    required this.radius,
    required this.progress,
  });

  final Offset center;
  final double radius;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    final mist = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    for (var cloud = 0; cloud < 12; cloud++) {
      final angle = cloud * math.pi / 6 + progress * .35;
      final distance = radius * (.35 + progress * (1.1 + cloud % 3 * .28));
      final cloudCenter = center +
          Offset(math.cos(angle), math.sin(angle)) * distance;
      final cloudRadius = radius * (.55 + (cloud % 4) * .13 + progress * .35);
      mist.color = (cloud.isEven
              ? const Color(0xFFBFFFFF)
              : const Color(0xFF7B3A8C))
          .withValues(alpha: fade * (cloud.isEven ? .24 : .15));
      canvas.drawCircle(cloudCenter, cloudRadius, mist);
    }
    final waterRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, radius * .10)
      ..color = const Color(0xFF8EFFFF).withValues(alpha: .48 * fade);
    canvas.drawCircle(center, radius * (1.4 + progress * 3.8), waterRing);
  }

  @override
  bool shouldRepaint(covariant _KapreImpactAftermathPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.center != center ||
      oldDelegate.radius != radius;
}
