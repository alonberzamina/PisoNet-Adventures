
class KapreHitPresentation {
  const KapreHitPresentation({
    required this.pose,
    required this.flashOpacity,
    required this.debrisProgress,
  });

  final String pose;
  final double flashOpacity;
  final double debrisProgress;
}

KapreHitPresentation sampleKapreHitPresentation(
  double progress, {
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (reduceMotion) {
    return KapreHitPresentation(
      pose: t < .52 ? 'hit_2' : 'hit_3',
      flashOpacity: t < .42 ? .72 : 0,
      debrisProgress: t,
    );
  }

  if (t < .20) {
    final p = t / .20;
    return KapreHitPresentation(
      pose: 'hit_1',
      flashOpacity: (.92 * (1 - p * .35)).clamp(0.0, .92),
      debrisProgress: p * .18,
    );
  }

  if (t < .56) {
    final p = (t - .20) / .36;
    return KapreHitPresentation(
      pose: 'hit_2',
      flashOpacity: (.60 * (1 - p)).clamp(0.0, .60),
      debrisProgress: .18 + .54 * p,
    );
  }

  final p = (t - .56) / .44;
  return KapreHitPresentation(
    pose: 'hit_3',
    flashOpacity: 0,
    debrisProgress: .72 + .28 * p,
  );
}
