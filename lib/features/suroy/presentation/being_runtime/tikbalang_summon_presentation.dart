class TikbalangSummonPresentation {
  const TikbalangSummonPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.reveal,
    required this.effectOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double reveal;
  final double effectOpacity;
}

TikbalangSummonPresentation sampleTikbalangSummonPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangSummonPresentation(
      pose: t < .72 ? 'alert' : 'idle_1',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      reveal: t < .18 ? 0 : 1,
      effectOpacity: t < .62 ? .45 : 0,
    );
  }

  if (t < .24) {
    final p = t / .24;
    return TikbalangSummonPresentation(
      pose: 'idle_1',
      x: -direction * .014 * (1 - p),
      y: .16 - .08 * p,
      rotation: direction * .018 * (1 - p),
      scaleX: .82 + .08 * p,
      scaleY: .78 + .12 * p,
      reveal: (.10 + .55 * p).clamp(0.0, 1.0),
      effectOpacity: (.30 + .55 * p).clamp(0.0, 1.0),
    );
  }

  if (t < .58) {
    final p = (t - .24) / .34;
    final rise = 1 - (1 - p) * (1 - p);
    return TikbalangSummonPresentation(
      pose: p < .55 ? 'alert' : 'move_2',
      x: direction * .018 * p,
      y: .08 * (1 - rise) - .035 * rise,
      rotation: -direction * .035 * p,
      scaleX: .90 + .10 * rise,
      scaleY: .90 + .11 * rise,
      reveal: (.65 + .35 * rise).clamp(0.0, 1.0),
      effectOpacity: (.85 - .15 * p).clamp(0.0, 1.0),
    );
  }

  if (t < .82) {
    final p = (t - .58) / .24;
    return TikbalangSummonPresentation(
      pose: 'alert',
      x: direction * .018 * (1 - p),
      y: -.035 * (1 - p),
      rotation: -direction * .035 * (1 - p),
      scaleX: 1.00 + .025 * (1 - p),
      scaleY: 1.01 - .010 * p,
      reveal: 1,
      effectOpacity: (.70 * (1 - p)).clamp(0.0, 1.0),
    );
  }

  final p = (t - .82) / .18;
  return TikbalangSummonPresentation(
    pose: 'idle_1',
    x: 0,
    y: 0,
    rotation: direction * .012 * (1 - p),
    scaleX: 1,
    scaleY: 1,
    reveal: 1,
    effectOpacity: 0,
  );
}
