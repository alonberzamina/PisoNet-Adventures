
class TikbalangHagisSangaPresentation {
  const TikbalangHagisSangaPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.projectileVisible,
    required this.projectileProgress,
    required this.returning,
    required this.impactOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final bool projectileVisible;
  final double projectileProgress;
  final bool returning;
  final double impactOpacity;
}

TikbalangHagisSangaPresentation sampleTikbalangHagisSangaPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangHagisSangaPresentation(
      pose: t < .76 ? 'alert' : 'idle_1',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      projectileVisible: t >= .30 && t < .72,
      projectileProgress: ((t - .30) / .42).clamp(0.0, 1.0),
      returning: t >= .54,
      impactOpacity: t >= .48 && t < .60 ? .55 : 0,
    );
  }

  if (t < .24) {
    final p = t / .24;
    return TikbalangHagisSangaPresentation(
      pose: 'alert',
      x: -direction * .025 * p,
      y: -.016 * p,
      rotation: direction * .055 * p,
      scaleX: 1 - .020 * p,
      scaleY: 1 + .020 * p,
      projectileVisible: false,
      projectileProgress: 0,
      returning: false,
      impactOpacity: 0,
    );
  }

  if (t < .38) {
    final p = (t - .24) / .14;
    return TikbalangHagisSangaPresentation(
      pose: 'move_3',
      x: direction * (-.025 + .065 * p),
      y: -.016 - .030 * (1 - (2 * p - 1).abs()),
      rotation: direction * (.055 - .13 * p),
      scaleX: .98 + .035 * p,
      scaleY: 1.02 - .030 * p,
      projectileVisible: p >= .35,
      projectileProgress: ((p - .35) / .65).clamp(0.0, 1.0) * .28,
      returning: false,
      impactOpacity: 0,
    );
  }

  if (t < .56) {
    final p = (t - .38) / .18;
    return TikbalangHagisSangaPresentation(
      pose: 'move_3',
      x: direction * (.040 - .018 * p),
      y: -.025 * (1 - p),
      rotation: -direction * (.075 - .035 * p),
      scaleX: 1.015 - .015 * p,
      scaleY: .99 + .010 * p,
      projectileVisible: true,
      projectileProgress: .28 + .72 * p,
      returning: false,
      impactOpacity: p > .78 ? ((p - .78) / .22).clamp(0.0, 1.0) : 0,
    );
  }

  if (t < .76) {
    final p = (t - .56) / .20;
    return TikbalangHagisSangaPresentation(
      pose: 'alert',
      x: direction * .022 * (1 - p),
      y: 0,
      rotation: -direction * .040 * (1 - p),
      scaleX: 1,
      scaleY: 1,
      projectileVisible: p < .86,
      projectileProgress: 1 - p,
      returning: true,
      impactOpacity: (1 - p * 2.2).clamp(0.0, 1.0),
    );
  }

  final p = (t - .76) / .24;
  return TikbalangHagisSangaPresentation(
    pose: p < .42 ? 'alert' : 'idle_1',
    x: 0,
    y: 0,
    rotation: direction * .022 * (1 - p),
    scaleX: 1,
    scaleY: 1,
    projectileVisible: false,
    projectileProgress: 0,
    returning: false,
    impactOpacity: 0,
  );
}
