import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;
import 'suroy_bakunawa_battlefield_presentation.dart';
import 'suroy_fog_of_war_overlay.dart';
import 'suroy_gaba_bakunawa_court_art.dart';
import 'suroy_nanai_tutorial_alitaptap_guide.dart';

class SuroyNanaiAlitaptapRevealTiming {
  const SuroyNanaiAlitaptapRevealTiming._();

  static Duration armyReveal(bool reduceMotion) =>
      Duration(milliseconds: reduceMotion ? 700 : 3800);

  static Duration total(bool reduceMotion) =>
      Duration(milliseconds: reduceMotion ? 1100 : 5200);

  /// Full-canvas fog extent behind Nanai's left-to-right Alitaptap front.
  /// The completed value deliberately travels beyond the right edge so no
  /// polygon seam or lower-row zigzag can remain on the live Court.
  static double fogClearExtent(double width, double progress) {
    final sweep = Curves.easeInOutCubic.transform(
      ((progress - .14) / .66).clamp(0.0, 1.0).toDouble(),
    );
    return width * (-.08 + 1.16 * sweep);
  }
}

/// Clears the complete fog canvas from left to right as Alitaptap cross the
/// live Siquijor Court. The authored hex list remains the repaint identity and
/// durable completion still discovers all 30 hexes through the domain owner.
class SuroyAlitaptapFogRevealOverlay extends StatelessWidget {
  const SuroyAlitaptapFogRevealOverlay({
    super.key,
    required this.hexes,
    required this.serial,
  });

  final List<SuroyFogMaskHex> hexes;
  final int serial;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey<String>('k1068_alitaptap_fog_reveal_$serial'),
        tween: Tween<double>(begin: 0, end: 1),
        duration: SuroyNanaiAlitaptapRevealTiming.total(reduceMotion),
        curve: Curves.easeInOutCubic,
        builder: (context, progress, child) => CustomPaint(
          key: const Key('k1068_alitaptap_fog_overlay'),
          painter: _SuroyAlitaptapFogPainter(hexes, progress),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SuroyAlitaptapFogPainter extends CustomPainter {
  const _SuroyAlitaptapFogPainter(this.hexes, this.progress);

  final List<SuroyFogMaskHex> hexes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final front = SuroyNanaiAlitaptapRevealTiming.fogClearExtent(
      size.width,
      progress,
    );

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xE80A1115),
    );
    if (front > 0) {
      canvas.drawRect(
        Rect.fromLTRB(0, 0, math.min(front, size.width), size.height),
        Paint()
          ..blendMode = BlendMode.dstOut
          ..color = Colors.black,
      );
    }
    canvas.restore();

    if (front > 0 && front < size.width) {
      canvas.drawRect(
        Rect.fromLTWH(front - 28, 0, 56, size.height),
        Paint()
          ..shader = const LinearGradient(
            colors: <Color>[
              Color(0x00F8D96B),
              Color(0xAAF8E58B),
              Color(0x00F8D96B),
            ],
          ).createShader(Rect.fromLTWH(front - 28, 0, 56, size.height))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SuroyAlitaptapFogPainter oldDelegate) =>
      oldDelegate.hexes != hexes || oldDelegate.progress != progress;
}

/// Nanai's Court-bound spell and Alitaptap sweep. The approved Bakunawa asset
/// is mounted only after the army-reveal boundary supplied by the screen.
class SuroyNanaiAlitaptapCourtOverlay extends StatelessWidget {
  const SuroyNanaiAlitaptapCourtOverlay({
    super.key,
    required this.geometry,
    required this.serial,
    required this.revealPlaying,
    required this.showBattlefield,
    this.bakunawaPhase = SuroyBakunawaVisualPhase.shrouded,
    this.bakunawaAttackPulse = 0,
    this.bakunawaAttackPlaying = false,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final int serial;
  final bool revealPlaying;
  final bool showBattlefield;
  final SuroyBakunawaVisualPhase bakunawaPhase;
  final int bakunawaAttackPulse;
  final bool bakunawaAttackPlaying;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final spellHex = geometry.centers.length > 12 ? 12 : 0;
    return IgnorePointer(
      child: Stack(
        key: const Key('k1068_alitaptap_court_overlay'),
        fit: StackFit.expand,
        children: <Widget>[
          if (revealPlaying)
            LayoutBuilder(
              builder: (context, constraints) =>
                  TweenAnimationBuilder<double>(
                key: ValueKey<String>('k1068_alitaptap_sweep_$serial'),
                tween: Tween<double>(begin: 0, end: 1),
                duration: SuroyNanaiAlitaptapRevealTiming.total(reduceMotion),
                curve: Curves.easeInOut,
                builder: (context, progress, child) {
                  final origin = geometry.centers[spellHex];
                  final travel = Curves.easeInOutCubic.transform(
                    ((progress - .1) / .72).clamp(0.0, 1.0).toDouble(),
                  );
                  final guideSize = math.min(
                    176.0,
                    constraints.maxHeight * .34,
                  );
                  final guideLeft = origin.dx +
                      (constraints.maxWidth - origin.dx + guideSize) * travel -
                      guideSize / 2;
                  return Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      CustomPaint(
                        painter: _SuroyNanaiSpellPainter(
                          geometry: geometry,
                          spellHex: spellHex,
                          progress: progress,
                        ),
                        size: Size.infinite,
                      ),
                      Positioned(
                        key: const Key(
                          'k1068_tutorial_alitaptap_reveal_front',
                        ),
                        left: guideLeft,
                        top: (constraints.maxHeight - guideSize) / 2,
                        width: guideSize,
                        height: guideSize,
                        child: const SuroyNanaiTutorialAlitaptapGuide(
                          clearCenter: true,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          if (showBattlefield)
            Align(
              key: const Key('k1068_gaba_bakunawa_staging'),
              alignment: Alignment.centerRight,
              child: SuroyGabaBakunawaCourtArt(
                phase: bakunawaPhase,
                attackPulse: bakunawaAttackPulse,
                attackPlaying: bakunawaAttackPlaying,
              ),
            ),
        ],
      ),
    );
  }
}

class _SuroyNanaiSpellPainter extends CustomPainter {
  const _SuroyNanaiSpellPainter({
    required this.geometry,
    required this.spellHex,
    required this.progress,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final int spellHex;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (geometry.centers.isEmpty) return;
    final origin = geometry.centers[spellHex];
    final build = Curves.easeOutCubic.transform(
      (progress / .28).clamp(0.0, 1.0).toDouble(),
    );
    final settle =
        ((progress - .84) / .16).clamp(0.0, 1.0).toDouble();
    final glyphRadius = geometry.radii[spellHex] * (1.05 + .28 * build);
    final glyph = Paint()
      ..color = const Color(0xFFFFE98A)
          .withValues(alpha: .82 * build * (1 - .7 * settle))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(origin, glyphRadius, glyph);
    canvas.drawCircle(origin, glyphRadius * .58, glyph);
    for (var ray = 0; ray < 8; ray++) {
      final angle = ray * math.pi / 4 + progress * math.pi * 1.5;
      canvas.drawLine(
        origin + Offset(math.cos(angle), math.sin(angle)) * glyphRadius * .68,
        origin + Offset(math.cos(angle), math.sin(angle)) * glyphRadius * 1.18,
        glyph,
      );
    }

  }

  @override
  bool shouldRepaint(covariant _SuroyNanaiSpellPainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.spellHex != spellHex ||
      oldDelegate.progress != progress;
}

/// Full-screen gate and cinematic bars for the K.10.68 Court one-shot.
class SuroyNanaiAlitaptapCinematicFrame extends StatelessWidget {
  const SuroyNanaiAlitaptapCinematicFrame({
    super.key,
    required this.saving,
    required this.error,
    required this.onRetry,
  });

  final bool saving;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => GestureDetector(
        key: const Key('k1068_alitaptap_cinematic_gate'),
        behavior: HitTestBehavior.opaque,
        onTap: error == null || saving ? null : onRetry,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                widthFactor: 1,
                heightFactor: .115,
                child: ColoredBox(
                  key: Key('k1068_alitaptap_letterbox_top'),
                  color: Colors.black,
                ),
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                widthFactor: 1,
                heightFactor: .115,
                child: ColoredBox(
                  key: Key('k1068_alitaptap_letterbox_bottom'),
                  color: Colors.black,
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: MediaQuery.sizeOf(context).height * .14,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: error == null
                    ? const Text(
                        'NANAI: ALITAPTAP—SHOW US WHAT THE FOG HIDES.',
                        key: Key('k1068_alitaptap_caption'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFE785),
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          shadows: <Shadow>[
                            Shadow(color: Colors.black, blurRadius: 8),
                          ],
                        ),
                      )
                    : Text(
                        '$error\nTAP TO RETRY',
                        key: const Key('k1068_alitaptap_retry'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFFFD2B5),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ),
      );
}
