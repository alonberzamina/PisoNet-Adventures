import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;

/// Court-bound telegraph for Sirena's already-authored Surge warning areas.
///
/// This widget owns presentation only. The persisted boss pattern remains the
/// sole authority for which hexes are warned and when the warning disappears.
class SuroySirenaWarningOverlay extends StatefulWidget {
  const SuroySirenaWarningOverlay({
    super.key,
    required this.geometry,
    required this.areas,
    this.reduceMotion = false,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final List<List<int>> areas;
  final bool reduceMotion;

  @override
  State<SuroySirenaWarningOverlay> createState() =>
      _SuroySirenaWarningOverlayState();
}

class _SuroySirenaWarningOverlayState
    extends State<SuroySirenaWarningOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant SuroySirenaWarningOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduceMotion != widget.reduceMotion) _syncMotion();
  }

  void _syncMotion() {
    if (widget.reduceMotion) {
      _pulse
        ..stop()
        ..value = .55;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warnedHexes = widget.areas.expand((area) => area).toList();
    return IgnorePointer(
      child: Semantics(
        label: 'Sirena Surge warning on ${warnedHexes.length} hexes',
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) => CustomPaint(
            key: const Key('sirena_warning_hex_overlay'),
            painter: _SuroySirenaWarningPainter(
              geometry: widget.geometry,
              areas: widget.areas,
              pulse: _pulse.value,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _SuroySirenaWarningPainter extends CustomPainter {
  const _SuroySirenaWarningPainter({
    required this.geometry,
    required this.areas,
    required this.pulse,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final List<List<int>> areas;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    for (var areaIndex = 0; areaIndex < areas.length; areaIndex++) {
      final area = areas[areaIndex];
      for (final hex in area) {
        if (hex < 0 ||
            hex >= geometry.polygons.length ||
            hex >= geometry.centers.length ||
            hex >= geometry.radii.length) {
          continue;
        }
        _paintHex(canvas, hex, areaIndex);
      }
    }
  }

  void _paintHex(Canvas canvas, int hex, int areaIndex) {
    final polygon = geometry.polygons[hex];
    if (polygon.length < 3) return;
    final path = Path()..moveTo(polygon.first.dx, polygon.first.dy);
    for (final point in polygon.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();

    final center = geometry.centers[hex];
    final radius = geometry.radii[hex];
    final phase = (pulse + areaIndex * .22) % 1.0;
    final strength = .22 + phase * .16;
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF19BFD0).withValues(alpha: strength)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF9BF8FF).withValues(alpha: .76 + phase * .24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 + phase * 1.4
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.save();
    canvas.clipPath(path);
    final wave = Paint()
      ..color = const Color(0xFFE1FDFF).withValues(alpha: .52 + phase * .28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    for (var line = -1; line <= 1; line++) {
      final y = center.dy + line * radius * .34 + (phase - .5) * radius * .16;
      final ripple = Path()..moveTo(center.dx - radius * .72, y);
      for (var segment = 1; segment <= 12; segment++) {
        final t = segment / 12;
        final x = center.dx - radius * .72 + radius * 1.44 * t;
        final dy = math.sin((t * math.pi * 3) + phase * math.pi * 2) *
            radius * .055;
        ripple.lineTo(x, y + dy);
      }
      canvas.drawPath(ripple, wave);
    }
    canvas.restore();

    canvas.drawCircle(
      center,
      radius * (.15 + phase * .08),
      Paint()
        ..color = const Color(0xFFF8D86A).withValues(alpha: .86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SuroySirenaWarningPainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.areas != areas ||
      oldDelegate.pulse != pulse;
}
