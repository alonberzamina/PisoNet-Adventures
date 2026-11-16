class TikbalangHitPresentation {
  const TikbalangHitPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.flashOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double flashOpacity;
}

TikbalangHitPresentation sampleTikbalangHitPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangHitPresentation(
      pose: t < .7 ? 'alert' : 'idle_1',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      flashOpacity: t < .28 ? .5 : 0,
    );
  }

  if (t < .20) {
    final p = t / .20;
    return TikbalangHitPresentation(
      pose: 'alert',
      x: -direction * .055 * p,
      y: -.018 * p,
      rotation: -direction * .055 * p,
      scaleX: 1 - .035 * p,
      scaleY: 1 + .025 * p,
      flashOpacity: (1 - p * .45).clamp(0.0, 1.0),
    );
  }

  if (t < .48) {
    final p = (t - .20) / .28;
    return TikbalangHitPresentation(
      pose: 'move_1',
      x: -direction * (.055 - .020 * p),
      y: -.018 * (1 - p),
      rotation: -direction * (.055 - .025 * p),
      scaleX: .965 + .020 * p,
      scaleY: 1.025 - .015 * p,
      flashOpacity: (.55 * (1 - p)).clamp(0.0, 1.0),
    );
  }

  if (t < .78) {
    final p = (t - .48) / .30;
    return TikbalangHitPresentation(
      pose: 'alert',
      x: -direction * .035 * (1 - p),
      y: 0,
      rotation: -direction * .030 * (1 - p),
      scaleX: .985 + .015 * p,
      scaleY: 1.010 - .010 * p,
      flashOpacity: 0,
    );
  }

  return const TikbalangHitPresentation(
    pose: 'idle_1',
    x: 0,
    y: 0,
    rotation: 0,
    scaleX: 1,
    scaleY: 1,
    flashOpacity: 0,
  );
}
