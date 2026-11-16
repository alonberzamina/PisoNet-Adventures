
class KapreDefeatPresentation {
  const KapreDefeatPresentation({
    required this.pose,
    required this.opacity,
    required this.dustProgress,
    required this.leafProgress,
    required this.groundShadow,
  });

  final String pose;
  final double opacity;
  final double dustProgress;
  final double leafProgress;
  final double groundShadow;
}

KapreDefeatPresentation sampleKapreDefeatPresentation(
  double progress, {
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (reduceMotion) {
    return KapreDefeatPresentation(
      pose: t < .55 ? 'defeat_2' : 'defeat_4',
      opacity: t < .84 ? 1 : ((1 - t) / .16).clamp(0.0, 1.0),
      dustProgress: t,
      leafProgress: t,
      groundShadow: .48,
    );
  }

  if (t < .20) {
    return KapreDefeatPresentation(
      pose: 'defeat_1',
      opacity: 1,
      dustProgress: t * .18,
      leafProgress: 0,
      groundShadow: .16 + t * .55,
    );
  }

  if (t < .44) {
    final p = (t - .20) / .24;
    return KapreDefeatPresentation(
      pose: 'defeat_2',
      opacity: 1,
      dustProgress: .18 + .28 * p,
      leafProgress: .08 * p,
      groundShadow: .27 + .15 * p,
    );
  }

  if (t < .68) {
    final p = (t - .44) / .24;
    return KapreDefeatPresentation(
      pose: 'defeat_3',
      opacity: 1,
      dustProgress: .46 + .30 * p,
      leafProgress: .08 + .28 * p,
      groundShadow: .42 + .10 * p,
    );
  }

  if (t < .86) {
    final p = (t - .68) / .18;
    return KapreDefeatPresentation(
      pose: 'defeat_4',
      opacity: 1,
      dustProgress: .76 + .18 * p,
      leafProgress: .36 + .34 * p,
      groundShadow: .52,
    );
  }

  final p = (t - .86) / .14;
  return KapreDefeatPresentation(
    pose: 'defeat_4',
    opacity: (1 - p).clamp(0.0, 1.0),
    dustProgress: .94 + .06 * p,
    leafProgress: .70 + .30 * p,
    groundShadow: .52 * (1 - p),
  );
}
