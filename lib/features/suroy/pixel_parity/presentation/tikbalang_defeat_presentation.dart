
class TikbalangDefeatPresentation {
  const TikbalangDefeatPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.effectOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double effectOpacity;
}

TikbalangDefeatPresentation sampleTikbalangDefeatPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangDefeatPresentation(
      pose: t < .55 ? 'alert' : 'idle_1',
      x: 0,
      y: t < .55 ? 0 : .10,
      rotation: t < .55 ? 0 : -direction * .08,
      scaleX: t < .55 ? 1 : .94,
      scaleY: t < .55 ? 1 : .78,
      effectOpacity: t >= .45 && t < .72 ? .35 : 0,
    );
  }

  if (t < .20) {
    final p = t / .20;
    return TikbalangDefeatPresentation(
      pose: 'alert',
      x: -direction * .035 * p,
      y: -.012 * p,
      rotation: -direction * .035 * p,
      scaleX: 1 - .020 * p,
      scaleY: 1 + .015 * p,
      effectOpacity: 0,
    );
  }

  if (t < .52) {
    final p = (t - .20) / .32;
    return TikbalangDefeatPresentation(
      pose: p < .55 ? 'move_1' : 'move_3',
      x: -direction * (.035 + .030 * p),
      y: .12 * p,
      rotation: -direction * (.035 + .12 * p),
      scaleX: .98 - .035 * p,
      scaleY: 1.015 - .20 * p,
      effectOpacity: p > .62 ? ((p - .62) / .38).clamp(0.0, 1.0) : 0,
    );
  }

  if (t < .76) {
    final p = (t - .52) / .24;
    return TikbalangDefeatPresentation(
      pose: 'idle_1',
      x: -direction * .065 * (1 - .35 * p),
      y: .12 + .045 * p,
      rotation: -direction * (.155 - .040 * p),
      scaleX: .945 - .010 * p,
      scaleY: .815 - .045 * p,
      effectOpacity: (1 - p).clamp(0.0, 1.0),
    );
  }

  final p = (t - .76) / .24;
  return TikbalangDefeatPresentation(
    pose: 'idle_1',
    x: -direction * .042 * (1 - .35 * p),
    y: .165,
    rotation: -direction * (.115 - .015 * p),
    scaleX: .935,
    scaleY: .77,
    effectOpacity: 0,
  );
}
