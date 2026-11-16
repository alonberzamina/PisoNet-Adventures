import 'dart:math' as math;

class GauntletReceiverLayout {
  const GauntletReceiverLayout({
    required this.visualWidth,
    required this.visualHeight,
    required this.touchWidth,
    required this.top,
    required this.edgeOffset,
  });

  final double visualWidth;
  final double visualHeight;
  final double touchWidth;
  final double top;
  final double edgeOffset;

  static GauntletReceiverLayout forViewport({
    required double viewportWidth,
    required double viewportHeight,
  }){
    final safeWidth=math.max(320.0,viewportWidth);
    final safeHeight=math.max(240.0,viewportHeight);
    final topClearance=(safeHeight*.10).clamp(48.0,104.0).toDouble();
    final bottomClearance=(safeHeight*.16).clamp(72.0,140.0).toDouble();
    final availableHeight=math.max(
      120.0,
      safeHeight-topClearance-bottomClearance,
    );
    // Phones retain the approved B2.96 proportions. Once the shortest side
    // reaches tablet territory, the complete summoning device grows with the
    // physical canvas instead of remaining phone-sized in a large side gutter.
    final shortestSide=math.min(safeWidth,safeHeight);
    final tabletProgress=((shortestSide-600.0)/300.0).clamp(0.0,1.0);
    final tabletScale=1.0+(.40*tabletProgress);
    final visualHeight=(availableHeight*.48*tabletScale)
        .clamp(92.0,360.0)
        .toDouble();
    final widthCap=(safeWidth*(.12+.02*tabletProgress))
        .clamp(44.0,180.0)
        .toDouble();
    final visualWidth=math.min(visualHeight*.58,widthCap);
    final touchWidth=math.max(44.0,visualWidth);
    final minimumCenter=topClearance+visualHeight/2;
    final maximumCenter=safeHeight-bottomClearance-visualHeight/2;
    final desiredCenter=safeHeight*.36;
    final center=maximumCenter<minimumCenter
        ?minimumCenter
        :desiredCenter.clamp(minimumCenter,maximumCenter).toDouble();
    return GauntletReceiverLayout(
      visualWidth:visualWidth,
      visualHeight:visualHeight,
      touchWidth:touchWidth,
      top:center-visualHeight/2,
      edgeOffset:0,
    );
  }
}
