import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;
import 'suroy_fog_of_war_overlay.dart';

class SuroyCoinShineFogClearTiming {
  const SuroyCoinShineFogClearTiming._();

  static Duration total(bool reduceMotion) =>
      Duration(milliseconds: reduceMotion ? 900 : 4300);
}

/// Replaces the ordinary fog layer while the Coin light crosses the Court.
class SuroyCoinFogClearOverlay extends StatelessWidget {
  const SuroyCoinFogClearOverlay({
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
        key: ValueKey<String>('k1063_coin_fog_clear_$serial'),
        tween: Tween<double>(begin: 0, end: 1),
        duration: SuroyCoinShineFogClearTiming.total(reduceMotion),
        curve: Curves.easeInOutCubic,
        builder: (context, progress, child) => CustomPaint(
          key: const Key('k1063_coin_fog_clear_overlay'),
          painter: _SuroyCoinFogClearPainter(hexes, progress),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SuroyCoinFogClearPainter extends CustomPainter {
  const _SuroyCoinFogClearPainter(this.hexes, this.progress);

  final List<SuroyFogMaskHex> hexes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final clear = Curves.easeInOutCubic.transform(
      ((progress - .32) / .58).clamp(0.0, 1.0).toDouble(),
    );
    if (clear >= 1) return;
    final center = Offset(size.width * .5, size.height * .5);
    final maximumRadius = math.sqrt(
      size.width * size.width + size.height * size.height,
    );

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xE40A1115),
    );
    if (clear > 0) {
      canvas.drawCircle(
        center,
        maximumRadius * clear,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..shader = RadialGradient(
            colors: const <Color>[
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
            stops: const <double>[0, .78, 1],
          ).createShader(
            Rect.fromCircle(center: center, radius: maximumRadius * clear),
          ),
      );
    }
    canvas.restore();

    final goldWave =
        ((progress - .35) / .5).clamp(0.0, 1.0).toDouble();
    if (goldWave > 0 && goldWave < 1) {
      canvas.drawCircle(
        center,
        maximumRadius * goldWave,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18 * (1 - goldWave) + 2
          ..color = const Color(0xFFEBCB62).withValues(
            alpha: .7 * (1 - goldWave),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SuroyCoinFogClearPainter oldDelegate) =>
      oldDelegate.hexes != hexes || oldDelegate.progress != progress;
}

/// Court-bound light from the surviving trio's existing Coin positions.
class SuroyCoinShineCourtOverlay extends StatelessWidget {
  const SuroyCoinShineCourtOverlay({
    super.key,
    required this.geometry,
    required this.coinHexes,
    required this.serial,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final Set<int> coinHexes;
  final int serial;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey<String>('k1063_coin_shine_$serial'),
        tween: Tween<double>(begin: 0, end: 1),
        duration: SuroyCoinShineFogClearTiming.total(reduceMotion),
        curve: Curves.easeInOutCubic,
        builder: (context, progress, child) => CustomPaint(
          key: const Key('k1063_coin_shine_overlay'),
          painter: _SuroyCoinShinePainter(
            geometry: geometry,
            coinHexes: coinHexes,
            progress: progress,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SuroyCoinShinePainter extends CustomPainter {
  const _SuroyCoinShinePainter({
    required this.geometry,
    required this.coinHexes,
    required this.progress,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final Set<int> coinHexes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final build = Curves.easeOutCubic.transform(
      (progress / .42).clamp(0.0, 1.0).toDouble(),
    );
    final settle =
        ((progress - .75) / .25).clamp(0.0, 1.0).toDouble();
    final pulse = .78 + .22 * math.sin(progress * math.pi * 10);
    for (final hex in coinHexes) {
      if (hex < 0 || hex >= geometry.centers.length) continue;
      final center = geometry.centers[hex];
      final radius = geometry.radii[hex] * (1.1 + .45 * build);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFFFFF6B0).withValues(alpha: .8 * build),
              const Color(0xFFE8B93E).withValues(
                alpha: .5 * build * pulse * (1 - .45 * settle),
              ),
              const Color(0x00E8B93E),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
      final coinRadius = geometry.radii[hex] * (.12 + .035 * pulse);
      canvas.drawCircle(
        center,
        coinRadius,
        Paint()
          ..color = const Color(0xFFFFDF64).withValues(alpha: build),
      );
      canvas.drawCircle(
        center,
        coinRadius * .72,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0xFFFFF7C4).withValues(alpha: build),
      );
      for (var ray = 0; ray < 8; ray++) {
        final angle = ray * math.pi / 4 + progress * math.pi;
        final inner = radius * .55;
        final outer = radius * (1.2 + .3 * pulse);
        canvas.drawLine(
          center + Offset(math.cos(angle), math.sin(angle)) * inner,
          center + Offset(math.cos(angle), math.sin(angle)) * outer,
          Paint()
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFFFE67D).withValues(
              alpha: .75 * build * (1 - .7 * settle),
            ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SuroyCoinShinePainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.coinHexes != coinHexes ||
      oldDelegate.progress != progress;
}

/// Keeps HUD controls and hex chrome behind the authored Court presentation.
class SuroyCoinShineFogClearCinematicFrame extends StatelessWidget {
  const SuroyCoinShineFogClearCinematicFrame({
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
        key: const Key('k1063_coin_cinematic_gate'),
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
                  key: Key('k1063_coin_letterbox_top'),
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
                  key: Key('k1063_coin_letterbox_bottom'),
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
                        'THE OLD COINS ANSWER',
                        key: Key('k1063_coin_caption'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFE785),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.2,
                          shadows: <Shadow>[
                            Shadow(color: Colors.black, blurRadius: 8),
                          ],
                        ),
                      )
                    : Text(
                        '$error\nTAP TO RETRY',
                        key: const Key('k1063_coin_retry'),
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
