import 'package:flutter/material.dart';

import '../domain/suroy_court_3x10_foundation.dart';

/// Suroy-owned renderer for the 3x10 exact-hex court lattice.
/// No Dula presentation or gameplay code is imported.
class SuroyCourt3x10Renderer extends StatelessWidget {
  const SuroyCourt3x10Renderer({
    super.key,
    required this.layout,
    this.activeHex,
    this.highlightedHexes = const <int>{},
    this.showIdleMesh = true,
  });

  final SuroyCourt3x10Layout layout;
  final int? activeHex;
  final Set<int> highlightedHexes;
  final bool showIdleMesh;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          key: const Key('suroy_court_3x10_renderer'),
          painter: _SuroyCourt3x10Painter(
            layout: layout,
            activeHex: activeHex,
            highlightedHexes: highlightedHexes,
            showIdleMesh: showIdleMesh,
          ),
          size: Size.infinite,
        ),
      );
}

class _SuroyCourt3x10Painter extends CustomPainter {
  const _SuroyCourt3x10Painter({
    required this.layout,
    required this.activeHex,
    required this.highlightedHexes,
    required this.showIdleMesh,
  });

  final SuroyCourt3x10Layout layout;
  final int? activeHex;
  final Set<int> highlightedHexes;
  final bool showIdleMesh;

  Path _path(List<Offset> polygon) {
    final path = Path()..moveTo(polygon.first.dx, polygon.first.dy);
    for (final point in polygon.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final idle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..color = const Color(0x6689A18E);
    final highlight = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0x2439A7D8);
    final highlightStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..color = const Color(0xAA78CAE8);
    final activeFill = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0x24FFD86B);
    final activeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = const Color(0xFFFFD86B);

    for (var hex = 0; hex < layout.polygons.length; hex++) {
      final path = _path(layout.polygons[hex]);
      if (showIdleMesh) canvas.drawPath(path, idle);
      if (highlightedHexes.contains(hex)) {
        canvas.drawPath(path, highlight);
        canvas.drawPath(path, highlightStroke);
      }
      if (activeHex == hex) {
        canvas.drawPath(path, activeFill);
        canvas.drawPath(path, activeStroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SuroyCourt3x10Painter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.activeHex != activeHex ||
      oldDelegate.highlightedHexes != highlightedHexes ||
      oldDelegate.showIdleMesh != showIdleMesh;
}
