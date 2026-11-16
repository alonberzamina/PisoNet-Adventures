
class KapreSummonPresentation {
  const KapreSummonPresentation({
    required this.pose,
    required this.reveal,
    required this.groundOpacity,
    required this.rootProgress,
    required this.smokeProgress,
    required this.settleProgress,
  });

  final String pose;
  final double reveal;
  final double groundOpacity;
  final double rootProgress;
  final double smokeProgress;
  final double settleProgress;
}

KapreSummonPresentation sampleKapreSummonPresentation(
  double progress, {
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (reduceMotion) {
    return KapreSummonPresentation(
      pose: t < .48 ? 'summon_2' : 'summon_3',
      reveal: 1,
      groundOpacity: t < .72 ? .48 : .18,
      rootProgress: t,
      smokeProgress: t,
      settleProgress: t,
    );
  }

  if (t < .18) {
    final p = t / .18;
    return KapreSummonPresentation(
      pose: 'summon_1',
      reveal: .10 + .18 * p,
      groundOpacity: .20 + .42 * p,
      rootProgress: .16 * p,
      smokeProgress: .08 * p,
      settleProgress: 0,
    );
  }

  if (t < .44) {
    final p = (t - .18) / .26;
    return KapreSummonPresentation(
      pose: 'summon_1',
      reveal: .28 + .36 * p,
      groundOpacity: .62,
      rootProgress: .16 + .46 * p,
      smokeProgress: .08 + .38 * p,
      settleProgress: 0,
    );
  }

  if (t < .72) {
    final p = (t - .44) / .28;
    return KapreSummonPresentation(
      pose: 'summon_2',
      reveal: .64 + .36 * p,
      groundOpacity: .62 - .18 * p,
      rootProgress: .62 + .30 * p,
      smokeProgress: .46 + .42 * p,
      settleProgress: .18 * p,
    );
  }

  final p = (t - .72) / .28;
  return KapreSummonPresentation(
    pose: 'summon_3',
    reveal: 1,
    groundOpacity: .44 * (1 - p),
    rootProgress: .92 + .08 * p,
    smokeProgress: .88 + .12 * p,
    settleProgress: .18 + .82 * p,
  );
}
