
class KapreUsokPresentation {
  const KapreUsokPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.smokeOpacity,
    required this.smokeProgress,
    required this.burstProgress,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double smokeOpacity;
  final double smokeProgress;
  final double burstProgress;
}

KapreUsokPresentation sampleKapreUsokPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return KapreUsokPresentation(
      pose: t < .44 ? 'usok_1' : t < .70 ? 'usok_2' : 'usok_3',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      smokeOpacity: t >= .30 && t < .92 ? .72 : 0,
      smokeProgress: ((t - .24) / .68).clamp(0.0, 1.0),
      burstProgress: ((t - .46) / .34).clamp(0.0, 1.0),
    );
  }

  if (t < .24) {
    final p = t / .24;
    return KapreUsokPresentation(
      pose: 'usok_1',
      x: -direction * .018 * p,
      y: -.010 * p,
      rotation: direction * .020 * p,
      scaleX: 1 - .010 * p,
      scaleY: 1 + .012 * p,
      smokeOpacity: .12 * p,
      smokeProgress: .10 * p,
      burstProgress: 0,
    );
  }

  if (t < .46) {
    final p = (t - .24) / .22;
    return KapreUsokPresentation(
      pose: 'usok_2',
      x: -direction * (.018 + .012 * p),
      y: -.010 - .020 * p,
      rotation: direction * (.020 + .030 * p),
      scaleX: .990 + .012 * p,
      scaleY: 1.012 + .018 * p,
      smokeOpacity: .18 + .34 * p,
      smokeProgress: .10 + .28 * p,
      burstProgress: 0,
    );
  }

  if (t < .64) {
    final p = (t - .46) / .18;
    return KapreUsokPresentation(
      pose: 'usok_2',
      x: direction * (-.030 + .058 * p),
      y: -.030 + .010 * p,
      rotation: direction * (.050 - .090 * p),
      scaleX: 1.002 + .025 * p,
      scaleY: 1.030 - .020 * p,
      smokeOpacity: .52 + .40 * p,
      smokeProgress: .38 + .30 * p,
      burstProgress: p,
    );
  }

  if (t < .82) {
    final p = (t - .64) / .18;
    return KapreUsokPresentation(
      pose: 'usok_3',
      x: direction * (.028 + .032 * (1 - p)),
      y: -.020 + .018 * p,
      rotation: -direction * (.040 * (1 - p)),
      scaleX: 1.027 - .018 * p,
      scaleY: 1.010 - .010 * p,
      smokeOpacity: .92 - .18 * p,
      smokeProgress: .68 + .24 * p,
      burstProgress: 1,
    );
  }

  final p = (t - .82) / .18;
  return KapreUsokPresentation(
    pose: 'usok_3',
    x: direction * .028 * (1 - p),
    y: -.002 * (1 - p),
    rotation: 0,
    scaleX: 1.009 - .009 * p,
    scaleY: 1,
    smokeOpacity: .74 * (1 - p),
    smokeProgress: .92 + .08 * p,
    burstProgress: 1,
  );
}
