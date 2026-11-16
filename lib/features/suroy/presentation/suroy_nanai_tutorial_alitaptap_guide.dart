import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Suroy-owned isolation of Nanai's established Dula tutorial Alitaptap.
///
/// Provenance: `_NanaiAlitaptapGuide` and `_AlitaptapPainter` in the frozen
/// Dula Court prototype. Keep its three-second orbit, colors, clear-center
/// four-firefly guide, wing geometry, halo geometry and semantics in parity. Suroy
/// deliberately owns this copy so its runtime never imports Dula internals.
class SuroyNanaiTutorialAlitaptapGuide extends StatefulWidget {
  const SuroyNanaiTutorialAlitaptapGuide({
    super.key,
    this.clearCenter = false,
    this.showHalo = true,
  });

  final bool clearCenter;
  final bool showHalo;

  @override
  State<SuroyNanaiTutorialAlitaptapGuide> createState() =>
      _SuroyNanaiTutorialAlitaptapGuideState();
}

class _SuroyNanaiTutorialAlitaptapGuideState
    extends State<SuroyNanaiTutorialAlitaptapGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: 'Nanai’s alitaptap marks what to tap',
      child: reduceMotion
          ? CustomPaint(
              painter: SuroyNanaiTutorialAlitaptapPainter(
                .125,
                clearCenter: widget.clearCenter,
                showHalo: widget.showHalo,
              ),
            )
          : AnimatedBuilder(
              animation: _controller,
              builder: (_, child) => CustomPaint(
                painter: SuroyNanaiTutorialAlitaptapPainter(
                  _controller.value,
                  clearCenter: widget.clearCenter,
                  showHalo: widget.showHalo,
                ),
              ),
            ),
    );
  }
}

/// Exact Suroy isolation of the established tutorial painter.
class SuroyNanaiTutorialAlitaptapPainter extends CustomPainter {
  const SuroyNanaiTutorialAlitaptapPainter(
    this.phase, {
    required this.clearCenter,
    this.showHalo = true,
  });

  final double phase;
  final bool clearCenter;
  final bool showHalo;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const color = Color(0xFFCBFF72);
    const warm = Color(0xFFFFE47D);
    final pulse = .5 + .5 * math.sin(phase * math.pi * 2);
    final orbitRadius =
        clearCenter ? math.min(size.width, size.height) / 2 - 10 : 20.0;
    final haloRadius = clearCenter ? orbitRadius - 4 : 19 + 5 * pulse;
    if (showHalo) {
      canvas.drawCircle(
        center,
        haloRadius + 5 * pulse,
        Paint()
          ..color = color.withValues(
            alpha: clearCenter ? .035 : .08 + .08 * pulse,
          ),
      );
      canvas.drawCircle(
        center,
        haloRadius,
        Paint()
          ..color = color.withValues(alpha: .16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    for (var i = 0; i < 4; i++) {
      final angle = phase * math.pi * 2 + i * math.pi / 2;
      final radius = orbitRadius + (i.isEven ? 3 * pulse : 0);
      final point = center +
          Offset(
            math.cos(angle) * radius,
            math.sin(angle) * radius * .62,
          );
      _firefly(canvas, point, color, 1.5 + i * .12);
    }
    if (!clearCenter) {
      _firefly(
        canvas,
        center + Offset(0, -2 + 4 * math.sin(phase * math.pi * 2)),
        warm,
        2.4,
      );
    }
  }

  void _firefly(Canvas canvas, Offset point, Color color, double scale) {
    canvas.drawCircle(
      point,
      8 * scale,
      Paint()..color = color.withValues(alpha: .08),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: point + Offset(-3 * scale, 0),
        width: 5 * scale,
        height: 2.5 * scale,
      ),
      Paint()..color = Colors.white.withValues(alpha: .42),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: point + Offset(3 * scale, 0),
        width: 5 * scale,
        height: 2.5 * scale,
      ),
      Paint()..color = Colors.white.withValues(alpha: .42),
    );
    canvas.drawCircle(point, 1.8 * scale, Paint()..color = color);
    canvas.drawCircle(point, 1.0 * scale, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(
    covariant SuroyNanaiTutorialAlitaptapPainter oldDelegate,
  ) =>
      oldDelegate.phase != phase ||
      oldDelegate.clearCenter != clearCenter ||
      oldDelegate.showHalo != showHalo;
}
