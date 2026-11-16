import 'dart:math' as math;

import 'package:flutter/material.dart';

class SuroyFogMaskHex {
  const SuroyFogMaskHex({
    required this.center,
    required this.radius,
    this.polygon,
    required this.discovered,
    required this.visibleNow,
    required this.accessible,
  });

  final Offset center;
  final double radius;
  final List<Offset>? polygon;
  final bool discovered;
  final bool visibleNow;
  final bool accessible;
}

/// Fog-of-war presentation independent of Suroy movement/combat rules.
///
/// [terrainVeil] is the Story exploration mode: the whole unexplored court is
/// genuinely concealed, then exact shared-court polygons are revealed. This
/// avoids the rejected black-per-hex tiles while still making discovery real.
class SuroyFogOfWarOverlay extends StatelessWidget {
  const SuroyFogOfWarOverlay({
    super.key,
    required this.hexes,
    this.terrainVeil = false,
  });

  final List<SuroyFogMaskHex> hexes;
  final bool terrainVeil;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          key: const Key('m18_fog_of_war_overlay'),
          painter: _SuroyFogPainter(hexes, terrainVeil: terrainVeil),
          size: Size.infinite,
        ),
      );
}

class _SuroyFogPainter extends CustomPainter {
  const _SuroyFogPainter(
    this.hexes, {
    required this.terrainVeil,
  });

  final List<SuroyFogMaskHex> hexes;
  final bool terrainVeil;

  @override
  void paint(Canvas canvas, Size size) {
    if (terrainVeil) {
      _paintTerrainVeil(canvas, size);
      return;
    }

    final denseFog = Paint()..color = const Color(0xE60B1115);
    final memoryFog = Paint()..color = const Color(0x8A172126);

    for (final hex in hexes) {
      if (hex.visibleNow) continue;
      canvas.drawPath(_shape(hex), hex.discovered ? memoryFog : denseFog);
    }
  }

  void _paintTerrainVeil(Canvas canvas, Size size) {
    // Start with genuinely opaque unexplored terrain instead of a cosmetic
    // global tint. Exact Court-15 polygons then punch out visibility windows.
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xE40A1115),
    );

    for (final hex in hexes) {
      if (!hex.visibleNow && !hex.discovered) continue;
      final path = _shape(hex);
      final reveal = Paint()
        ..blendMode = BlendMode.dstOut
        ..color = hex.visibleNow
            ? const Color(0xFF000000)
            : const Color(0x99000000);
      canvas.drawPath(path, reveal);
    }
    canvas.restore();

    // Previously discovered terrain remains readable as memory, but is
    // visibly separated from the currently observable area.
    final memoryShade = Paint()..color = const Color(0x66131C21);
    for (final hex in hexes) {
      if (hex.discovered && !hex.visibleNow) {
        canvas.drawPath(_shape(hex), memoryShade);
      }
    }
  }

  Path _shape(SuroyFogMaskHex hex) {
    final polygon = hex.polygon;
    if (polygon != null && polygon.length >= 3) {
      final path = Path()..moveTo(polygon.first.dx, polygon.first.dy);
      for (final point in polygon.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      return path..close();
    }
    return _hexPath(hex.center, hex.radius);
  }

  Path _hexPath(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (-math.pi / 2) + (math.pi / 3 * i);
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _SuroyFogPainter oldDelegate) =>
      oldDelegate.hexes != hexes || oldDelegate.terrainVeil != terrainVeil;
}
