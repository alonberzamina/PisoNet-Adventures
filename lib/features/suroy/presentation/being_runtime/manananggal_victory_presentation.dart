class ManananggalVictoryPresentation {
  const ManananggalVictoryPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
}

ManananggalVictoryPresentation sampleManananggalVictoryPresentation(
  double progress,
) {
  final t = progress.clamp(0.0, 1.0);

  if (t < .24) {
    final p = (t / .24).clamp(0.0, 1.0);
    return ManananggalVictoryPresentation(
      pose: 'victory_rise',
      x: 0,
      y: .08 - .12 * p,
      rotation: -.035 + .035 * p,
      scaleX: .94 + .04 * p,
      scaleY: .94 + .06 * p,
    );
  }

  if (t < .50) {
    final p = ((t - .24) / .26).clamp(0.0, 1.0);
    return ManananggalVictoryPresentation(
      pose: 'victory_wing_spread',
      x: 0,
      y: -.04 - .015 * p,
      rotation: 0,
      scaleX: .98 + .08 * p,
      scaleY: 1.0 + .02 * p,
    );
  }

  if (t < .78) {
    final p = ((t - .50) / .28).clamp(0.0, 1.0);
    return ManananggalVictoryPresentation(
      pose: 'victory_triumph',
      x: 0,
      y: -.055 + .008 * p,
      rotation: .018 * (1 - p),
      scaleX: 1.06 - .02 * p,
      scaleY: 1.02,
    );
  }

  final p = ((t - .78) / .22).clamp(0.0, 1.0);
  return ManananggalVictoryPresentation(
    pose: 'victory_settle',
    x: 0,
    y: -.047 + .047 * p,
    rotation: 0,
    scaleX: 1.04 - .04 * p,
    scaleY: 1.02 - .02 * p,
  );
}
