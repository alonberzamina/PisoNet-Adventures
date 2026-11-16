import 'dart:math' as math;
import 'dart:ui';

/// Shared presentation/topology foundation extracted from the approved
/// Court 15/16/17 exact-hex implementation.
///
/// Logical shape: 3 rows x 10 columns = 30 exact hexes.
/// Legacy global hex IDs retain the proven Court 15 mapping so Dula, Suroy,
/// AI, persistence, and authored Story coordinates continue to agree.
class SuroyPixelCourt3x10Foundation {
  SuroyPixelCourt3x10Foundation._();

  static const int rowCount = 3;
  static const int columnCount = 10;
  static const int hexCount = rowCount * columnCount;

  static bool isValidHex(int hex) => hex >= 0 && hex < hexCount;

  static (int row, int column) coordinates(int globalHex) {
    final zone = globalHex ~/ 6;
    final local = globalHex % 6;
    final row = 2 - (local ~/ 2);
    final column = zone * 2 + (local % 2);
    return (row, column);
  }

  static int globalHexAt(int row, int column) {
    if (row < 0 ||
        row >= rowCount ||
        column < 0 ||
        column >= columnCount) {
      return -1;
    }
    final zone = column ~/ 2;
    final local = (2 - row) * 2 + (column % 2);
    return zone * 6 + local;
  }

  static Set<int> adjacentHexes(int globalHex) {
    if (!isValidHex(globalHex)) return const <int>{};
    final point = coordinates(globalHex);
    final row = point.$1;
    final column = point.$2;
    final deltas = row.isEven
        ? const <(int, int)>[
            (0, -1),
            (0, 1),
            (-1, -1),
            (-1, 0),
            (1, -1),
            (1, 0),
          ]
        : const <(int, int)>[
            (0, -1),
            (0, 1),
            (-1, 0),
            (-1, 1),
            (1, 0),
            (1, 1),
          ];
    return <int>{
      for (final delta in deltas)
        if (globalHexAt(row + delta.$1, column + delta.$2) >= 0)
          globalHexAt(row + delta.$1, column + delta.$2),
    };
  }

  /// Artwork-space center used by the approved Court 15 renderer before its
  /// per-zone localization step.
  static Offset artworkCenter(int globalHex) {
    final point = coordinates(globalHex);
    final row = point.$1;
    final column = point.$2;
    const radiusX = 48.0;
    const radiusY = 62.0;
    const firstCenterX = 49.0;
    const firstCenterY = 91.0;
    return Offset(
      firstCenterX + column * (radiusX * 2) + (row.isOdd ? radiusX : 0),
      firstCenterY + row * (radiusY * 1.5),
    );
  }

  static Offset projectArtworkVertex(Offset point) {
    const minY = 29.0;
    const maxY = 339.0;
    const courtCenterX = 505.0;
    final depth =
        ((point.dy - minY) / (maxY - minY)).clamp(0.0, 1.0).toDouble();
    final projectedDepth = math.pow(depth, 1.08).toDouble();
    final artworkDepthWidth = .965 + .07 * depth;
    return Offset(
      courtCenterX + (point.dx - courtCenterX) * artworkDepthWidth,
      minY + (maxY - minY) * projectedDepth,
    );
  }

  static List<Offset> artworkPolygon(int globalHex) {
    final center = artworkCenter(globalHex);
    const radiusX = 48.0;
    const radiusY = 62.0;
    return <Offset>[
      projectArtworkVertex(Offset(center.dx, center.dy - radiusY)),
      projectArtworkVertex(
        Offset(center.dx + radiusX, center.dy - radiusY * .5),
      ),
      projectArtworkVertex(
        Offset(center.dx + radiusX, center.dy + radiusY * .5),
      ),
      projectArtworkVertex(Offset(center.dx, center.dy + radiusY)),
      projectArtworkVertex(
        Offset(center.dx - radiusX, center.dy + radiusY * .5),
      ),
      projectArtworkVertex(
        Offset(center.dx - radiusX, center.dy - radiusY * .5),
      ),
    ];
  }

  /// Fits the approved global Court 15 artwork-space lattice into any
  /// full-court viewport while preserving the same 3x10 center relationships.
  static SuroyPixelCourt3x10Layout fit(
    Size viewport, {
    double horizontalFill = .94,
    double verticalFill = .82,
  }) {
    final polygons = <List<Offset>>[
      for (var hex = 0; hex < hexCount; hex++) artworkPolygon(hex),
    ];

    var bounds = Rect.fromPoints(polygons.first.first, polygons.first.first);
    for (final polygon in polygons) {
      for (final point in polygon) {
        bounds = bounds.expandToInclude(
          Rect.fromCircle(center: point, radius: .001),
        );
      }
    }

    final scale = math.min(
      viewport.width * horizontalFill / bounds.width,
      viewport.height * verticalFill / bounds.height,
    );
    final targetCenter = Offset(viewport.width / 2, viewport.height / 2);

    Offset transform(Offset point) => Offset(
          targetCenter.dx + (point.dx - bounds.center.dx) * scale,
          targetCenter.dy + (point.dy - bounds.center.dy) * scale,
        );

    final fittedPolygons = <List<Offset>>[
      for (final polygon in polygons)
        <Offset>[for (final point in polygon) transform(point)],
    ];
    final centers = <Offset>[
      for (var hex = 0; hex < hexCount; hex++)
        transform(projectArtworkVertex(artworkCenter(hex))),
    ];

    var fittedBounds = Rect.fromPoints(
      fittedPolygons.first.first,
      fittedPolygons.first.first,
    );
    for (final polygon in fittedPolygons) {
      for (final point in polygon) {
        fittedBounds = fittedBounds.expandToInclude(
          Rect.fromCircle(center: point, radius: .001),
        );
      }
    }

    final firstBounds = _polygonBounds(fittedPolygons.first);
    return SuroyPixelCourt3x10Layout(
      centers: List<Offset>.unmodifiable(centers),
      polygons: List<List<Offset>>.unmodifiable(
        fittedPolygons.map((polygon) => List<Offset>.unmodifiable(polygon)),
      ),
      bounds: fittedBounds,
      cellWidth: firstBounds.width,
      cellHeight: firstBounds.height,
    );
  }

  static Rect _polygonBounds(List<Offset> polygon) {
    var bounds = Rect.fromPoints(polygon.first, polygon.first);
    for (final point in polygon.skip(1)) {
      bounds = bounds.expandToInclude(
        Rect.fromCircle(center: point, radius: .001),
      );
    }
    return bounds;
  }
}

class SuroyPixelCourt3x10Layout {
  const SuroyPixelCourt3x10Layout({
    required this.centers,
    required this.polygons,
    required this.bounds,
    required this.cellWidth,
    required this.cellHeight,
  });

  final List<Offset> centers;
  final List<List<Offset>> polygons;
  final Rect bounds;
  final double cellWidth;
  final double cellHeight;

  double get hitRadius => (math.min(cellWidth, cellHeight) / 2).toDouble();
}
