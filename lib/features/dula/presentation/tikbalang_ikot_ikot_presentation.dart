class TikbalangIkotIkotPresentation {
  const TikbalangIkotIkotPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.effectOpacity,
    required this.effectSpin,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double effectOpacity;
  final double effectSpin;
}

TikbalangIkotIkotPresentation sampleTikbalangIkotIkotPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangIkotIkotPresentation(
      pose: t < .72 ? 'alert' : 'idle_1',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      effectOpacity: t >= .35 && t < .82 ? .55 : 0,
      effectSpin: 0,
    );
  }

  if (t < .22) {
    final p = t / .22;
    return TikbalangIkotIkotPresentation(
      pose: 'alert',
      x: -direction * .018 * p,
      y: -.016 * p,
      rotation: direction * .035 * p,
      scaleX: 1 - .015 * p,
      scaleY: 1 + .015 * p,
      effectOpacity: 0,
      effectSpin: 0,
    );
  }

  if (t < .66) {
    final p = (t - .22) / .44;
    final wave = p < .5 ? p / .5 : (1 - p) / .5;
    return TikbalangIkotIkotPresentation(
      pose: p < .34
          ? 'move_1'
          : p < .67
              ? 'move_2'
              : 'move_3',
      x: direction * (.025 * (2 * p - 1)),
      y: -.050 * wave,
      rotation: direction * (-.11 + .22 * p),
      scaleX: 1 + .025 * wave,
      scaleY: 1 - .025 * wave,
      effectOpacity: (.25 + .75 * wave).clamp(0.0, 1.0),
      effectSpin: direction * p * 2.6,
    );
  }

  if (t < .84) {
    final p = (t - .66) / .18;
    return TikbalangIkotIkotPresentation(
      pose: 'alert',
      x: direction * .020 * (1 - p),
      y: -.018 * (1 - p),
      rotation: direction * .040 * (1 - p),
      scaleX: 1.02 - .02 * p,
      scaleY: .99 + .01 * p,
      effectOpacity: (1 - p).clamp(0.0, 1.0),
      effectSpin: direction * (2.6 + .8 * p),
    );
  }

  final p = (t - .84) / .16;
  return TikbalangIkotIkotPresentation(
    pose: 'idle_1',
    x: 0,
    y: 0,
    rotation: direction * .018 * (1 - p),
    scaleX: 1,
    scaleY: 1,
    effectOpacity: 0,
    effectSpin: direction * 3.4,
  );
}
