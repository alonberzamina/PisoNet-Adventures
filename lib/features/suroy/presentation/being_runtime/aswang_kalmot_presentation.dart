
class AswangKalmotPresentation {
  const AswangKalmotPresentation({
    required this.pose,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
    required this.impactOpacity,
  });

  final String pose;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double impactOpacity;
}

AswangKalmotPresentation sampleAswangKalmotPresentation(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return AswangKalmotPresentation(
      pose: t < .30
          ? 'windup'
          : t < .56
              ? 'existing_03'
              : t < .74
                  ? 'impact'
                  : 'existing_04',
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      impactOpacity: t >= .50 && t < .70 ? .72 : 0,
    );
  }

  if (t < .18) {
    final p = t / .18;
    return AswangKalmotPresentation(
      pose: 'windup',
      x: -direction * .020 * p,
      y: -.018 * p,
      rotation: -direction * .035 * p,
      scaleX: 1 + .015 * p,
      scaleY: 1 - .012 * p,
      impactOpacity: 0,
    );
  }

  if (t < .40) {
    final p = (t - .18) / .22;
    return AswangKalmotPresentation(
      pose: 'existing_03',
      x: direction * (-.020 + .095 * p),
      y: -.018 - .022 * p,
      rotation: direction * (-.035 + .090 * p),
      scaleX: 1.015 + .040 * p,
      scaleY: .988 - .025 * p,
      impactOpacity: 0,
    );
  }

  if (t < .64) {
    final p = (t - .40) / .24;
    final impact = (1 - ((t - .54).abs() / .10)).clamp(0.0, 1.0);
    return AswangKalmotPresentation(
      pose: 'impact',
      x: direction * (.075 + .145 * p),
      y: -.040 + .016 * p,
      rotation: direction * (.055 + .070 * p),
      scaleX: 1.055 + .050 * p,
      scaleY: .963 - .030 * p,
      impactOpacity: (.96 * impact).clamp(0.0, .96),
    );
  }

  if (t < .82) {
    final p = (t - .64) / .18;
    return AswangKalmotPresentation(
      pose: 'existing_04',
      x: direction * (.220 - .100 * p),
      y: -.024 + .012 * p,
      rotation: direction * (.125 - .082 * p),
      scaleX: 1.105 - .050 * p,
      scaleY: .933 + .035 * p,
      impactOpacity: (.52 * (1 - p)).clamp(0.0, .52),
    );
  }

  final p = (t - .82) / .18;
  return AswangKalmotPresentation(
    pose: 'existing_03',
    x: direction * .120 * (1 - p),
    y: -.012 * (1 - p),
    rotation: direction * .043 * (1 - p),
    scaleX: 1.055 - .055 * p,
    scaleY: .968 + .032 * p,
    impactOpacity: 0,
  );
}
