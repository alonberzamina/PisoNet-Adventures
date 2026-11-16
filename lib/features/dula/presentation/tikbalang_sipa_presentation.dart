class TikbalangSipaPresentation {
  const TikbalangSipaPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.impactOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double impactOpacity;
}

const double tikbalangSipaImpactProgress = .54;

TikbalangSipaPresentation sampleTikbalangSipaPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangSipaPresentation(
      pose: t < tikbalangSipaImpactProgress ? 'alert' : 'idle_1',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      impactOpacity: 0,
    );
  }

  if (t < .24) {
    final p = t / .24;
    return TikbalangSipaPresentation(
      pose: 'alert',
      x: -direction * .022 * p,
      y: -.018 * p,
      rotation: direction * .030 * p,
      scaleX: 1 - .025 * p,
      scaleY: 1 + .025 * p,
      impactOpacity: 0,
    );
  }

  if (t < .54) {
    final p = (t - .24) / .30;
    return TikbalangSipaPresentation(
      pose: p < .52 ? 'move_1' : 'move_3',
      x: direction * (-.022 + .105 * p),
      y: -.018 - .060 * (1 - (2 * p - 1).abs()),
      rotation: direction * (.030 - .120 * p),
      scaleX: .975 + .075 * p,
      scaleY: 1.025 - .055 * p,
      impactOpacity:
          p > .72 ? ((p - .72) / .28).clamp(0.0, 1.0) : 0,
    );
  }

  if (t < .72) {
    final p = (t - .54) / .18;
    return TikbalangSipaPresentation(
      pose: 'move_3',
      x: direction * (.083 - .035 * p),
      y: -.040 * (1 - p),
      rotation: direction * (-.090 + .060 * p),
      scaleX: 1.05 - .035 * p,
      scaleY: .97 + .025 * p,
      impactOpacity: (1 - p).clamp(0.0, 1.0),
    );
  }

  final p = (t - .72) / .28;
  return TikbalangSipaPresentation(
    pose: p < .55 ? 'alert' : 'idle_1',
    x: direction * (.048 * (1 - p)),
    y: 0,
    rotation: direction * (-.030 * (1 - p)),
    scaleX: 1.015 - .015 * p,
    scaleY: .995 + .005 * p,
    impactOpacity: 0,
  );
}
