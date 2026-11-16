
class KapreHampasPresentation {
  const KapreHampasPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.impactOpacity,
    required this.shockProgress,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double impactOpacity;
  final double shockProgress;
}

KapreHampasPresentation sampleKapreHampasPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return KapreHampasPresentation(
      pose: t < .50 ? 'hampas_2' : t < .72 ? 'hampas_4' : 'hampas_6',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      impactOpacity: t >= .48 && t < .70 ? .72 : 0,
      shockProgress: t >= .52 ? ((t - .52) / .30).clamp(0.0, 1.0) : 0,
    );
  }

  if (t < .16) {
    final p = t / .16;
    return KapreHampasPresentation(
      pose: 'hampas_1',
      x: -direction * .018 * p,
      y: -.010 * p,
      rotation: direction * .018 * p,
      scaleX: 1.0,
      scaleY: 1.0,
      impactOpacity: 0,
      shockProgress: 0,
    );
  }

  if (t < .34) {
    final p = (t - .16) / .18;
    return KapreHampasPresentation(
      pose: 'hampas_2',
      x: -direction * (.018 + .020 * p),
      y: -.010 - .018 * p,
      rotation: direction * (.018 + .030 * p),
      scaleX: 1.0 + .008 * p,
      scaleY: 1.0 + .012 * p,
      impactOpacity: 0,
      shockProgress: 0,
    );
  }

  if (t < .48) {
    final p = (t - .34) / .14;
    return KapreHampasPresentation(
      pose: 'hampas_3',
      x: direction * (-.038 + .050 * p),
      y: -.028 + .010 * p,
      rotation: direction * (.048 - .100 * p),
      scaleX: 1.008 + .010 * p,
      scaleY: 1.012 - .006 * p,
      impactOpacity: 0,
      shockProgress: 0,
    );
  }

  if (t < .64) {
    final p = (t - .48) / .16;
    return KapreHampasPresentation(
      pose: 'hampas_4',
      x: direction * (.012 + .075 * p),
      y: -.018 + .040 * p,
      rotation: -direction * (.052 + .050 * p),
      scaleX: 1.018 + .025 * p,
      scaleY: 1.006 - .028 * p,
      impactOpacity: (1 - ((p - .28).abs() / .72)).clamp(0.0, 1.0),
      shockProgress: p,
    );
  }

  if (t < .80) {
    final p = (t - .64) / .16;
    return KapreHampasPresentation(
      pose: 'hampas_5',
      x: direction * (.087 - .028 * p),
      y: .022 - .010 * p,
      rotation: -direction * (.102 - .055 * p),
      scaleX: 1.043 - .018 * p,
      scaleY: .978 + .012 * p,
      impactOpacity: (1 - p).clamp(0.0, 1.0),
      shockProgress: 1,
    );
  }

  final p = (t - .80) / .20;
  return KapreHampasPresentation(
    pose: 'hampas_6',
    x: direction * .059 * (1 - p),
    y: .012 * (1 - p),
    rotation: -direction * .047 * (1 - p),
    scaleX: 1.025 - .025 * p,
    scaleY: .990 + .010 * p,
    impactOpacity: 0,
    shockProgress: 1,
  );
}
