
class KapreVictoryPresentation {
  const KapreVictoryPresentation({
    required this.pose,
    required this.leafProgress,
    required this.smokeProgress,
    required this.auraOpacity,
    required this.settleProgress,
  });

  final String pose;
  final double leafProgress;
  final double smokeProgress;
  final double auraOpacity;
  final double settleProgress;
}

KapreVictoryPresentation sampleKapreVictoryPresentation(
  double progress, {
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (reduceMotion) {
    return KapreVictoryPresentation(
      pose: t < .58 ? 'victory_3' : 'victory_4',
      leafProgress: t,
      smokeProgress: t,
      auraOpacity: t < .80 ? .52 : .20,
      settleProgress: t,
    );
  }

  if (t < .18) {
    return KapreVictoryPresentation(
      pose: 'victory_1',
      leafProgress: t * .20,
      smokeProgress: t * .16,
      auraOpacity: .10 + t * .55,
      settleProgress: 0,
    );
  }

  if (t < .42) {
    final p = (t - .18) / .24;
    return KapreVictoryPresentation(
      pose: 'victory_2',
      leafProgress: .20 + .32 * p,
      smokeProgress: .16 + .28 * p,
      auraOpacity: .20 + .38 * p,
      settleProgress: 0,
    );
  }

  if (t < .72) {
    final p = (t - .42) / .30;
    return KapreVictoryPresentation(
      pose: 'victory_3',
      leafProgress: .52 + .34 * p,
      smokeProgress: .44 + .38 * p,
      auraOpacity: .58 + .20 * (1 - (p - .5).abs() * 2).clamp(0.0, 1.0),
      settleProgress: .18 * p,
    );
  }

  final p = (t - .72) / .28;
  return KapreVictoryPresentation(
    pose: 'victory_4',
    leafProgress: .86 + .14 * p,
    smokeProgress: .82 + .18 * p,
    auraOpacity: .48 * (1 - p),
    settleProgress: .18 + .82 * p,
  );
}
