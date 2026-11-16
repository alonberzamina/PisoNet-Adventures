
class TikbalangVictoryPresentation {
  const TikbalangVictoryPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.effectOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double effectOpacity;
}

TikbalangVictoryPresentation sampleTikbalangVictoryPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return TikbalangVictoryPresentation(
      pose: t < .45 ? 'alert' : 'idle_1',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      effectOpacity: t < .70 ? .35 : 0,
    );
  }

  if (t < .22) {
    final p = t / .22;
    return TikbalangVictoryPresentation(
      pose: 'alert',
      x: -direction * .018 * (1 - p),
      y: -.012 * p,
      rotation: direction * .028 * p,
      scaleX: 1 + .010 * p,
      scaleY: 1 + .018 * p,
      effectOpacity: .10 + .20 * p,
    );
  }

  if (t < .50) {
    final p = (t - .22) / .28;
    return TikbalangVictoryPresentation(
      pose: p < .55 ? 'move_2' : 'move_3',
      x: direction * .018 * p,
      y: -.012 - .028 * (1 - (2 * p - 1).abs()),
      rotation: direction * (.028 - .070 * p),
      scaleX: 1.01 + .028 * p,
      scaleY: 1.018 - .010 * p,
      effectOpacity: (.30 + .45 * p).clamp(0.0, 1.0),
    );
  }

  if (t < .76) {
    final p = (t - .50) / .26;
    return TikbalangVictoryPresentation(
      pose: 'alert',
      x: direction * .018 * (1 - p),
      y: -.020 * (1 - p),
      rotation: -direction * .042 * (1 - p),
      scaleX: 1.038 - .028 * p,
      scaleY: 1.008 - .008 * p,
      effectOpacity: (.75 * (1 - p)).clamp(0.0, 1.0),
    );
  }

  final p = (t - .76) / .24;
  return TikbalangVictoryPresentation(
    pose: 'idle_1',
    x: 0,
    y: 0,
    rotation: direction * .012 * (1 - p),
    scaleX: 1.01,
    scaleY: 1.0,
    effectOpacity: 0,
  );
}
