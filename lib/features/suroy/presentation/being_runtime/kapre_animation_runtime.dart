
enum KapreAnimationState {
  idle,
  alert,
  move,
  attack1,
  attack2,
  hit,
  summon,
  defeat,
  victory,
}

class KapreAnimationContract {
  const KapreAnimationContract({
    required this.duration,
    this.impactProgress,
    this.releaseProgress,
  });

  final Duration duration;
  final double? impactProgress;
  final double? releaseProgress;
}

const Map<KapreAnimationState, KapreAnimationContract>
    kapreAnimationContracts = <KapreAnimationState, KapreAnimationContract>{
  KapreAnimationState.idle: KapreAnimationContract(
    duration: Duration(milliseconds: 1650),
  ),
  KapreAnimationState.alert: KapreAnimationContract(
    duration: Duration(milliseconds: 760),
  ),
  KapreAnimationState.move: KapreAnimationContract(
    duration: Duration(milliseconds: 1080),
  ),
  KapreAnimationState.attack1: KapreAnimationContract(
    duration: Duration(milliseconds: 980),
    impactProgress: .58,
  ),
  KapreAnimationState.attack2: KapreAnimationContract(
    duration: Duration(milliseconds: 1120),
    releaseProgress: .46,
  ),
  KapreAnimationState.hit: KapreAnimationContract(
    duration: Duration(milliseconds: 620),
  ),
  KapreAnimationState.summon: KapreAnimationContract(
    duration: Duration(milliseconds: 1180),
  ),
  KapreAnimationState.defeat: KapreAnimationContract(
    duration: Duration(milliseconds: 1320),
  ),
  KapreAnimationState.victory: KapreAnimationContract(
    duration: Duration(milliseconds: 1260),
  ),
};

String kapreAttackIdForState(KapreAnimationState state) {
  return switch (state) {
    KapreAnimationState.attack1 => 'kapre_heavy_strike',
    KapreAnimationState.attack2 => 'kapre_smoke_burst',
    _ => '',
  };
}

bool kapreUsesProductionBaseFrame(KapreAnimationState state) {
  return state == KapreAnimationState.idle ||
      state == KapreAnimationState.alert ||
      state == KapreAnimationState.move;
}

String kaprePoseName(
  KapreAnimationState state,
  double progress,
) {
  final t = progress.clamp(0.0, 1.0);

  return switch (state) {
    KapreAnimationState.idle => t < .34
        ? 'idle_1'
        : t < .67
            ? 'idle_2'
            : 'idle_3',
    KapreAnimationState.alert => 'alert',
    KapreAnimationState.move => t < .34
        ? 'move_1'
        : t < .67
            ? 'move_2'
            : 'move_3',
    KapreAnimationState.attack1 => 'alert',
    KapreAnimationState.attack2 => 'alert',
    KapreAnimationState.hit => 'alert',
    KapreAnimationState.summon => 'idle_1',
    KapreAnimationState.defeat => 'idle_1',
    KapreAnimationState.victory => 'alert',
  };
}

class KapreMotionSample {
  const KapreMotionSample({
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
  });

  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
}

KapreMotionSample sampleKapreMotion(
  KapreAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return const KapreMotionSample(
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
    );
  }

  switch (state) {
    case KapreAnimationState.idle:
      final wave = t < .5 ? t * 2 : (1 - t) * 2;
      return KapreMotionSample(
        x: direction * .004 * wave,
        y: -.010 * wave,
        rotation: direction * .006 * wave,
        scaleX: 1 + .004 * wave,
        scaleY: 1 + .008 * wave,
      );

    case KapreAnimationState.alert:
      return KapreMotionSample(
        x: direction * .006,
        y: -.008,
        rotation: -direction * .010,
        scaleX: 1.008,
        scaleY: 1.012,
      );

    case KapreAnimationState.move:
      final stride = t < .5 ? t * 2 : (1 - t) * 2;
      return KapreMotionSample(
        x: direction * .022 * t,
        y: -.018 * stride,
        rotation: direction * .018 * (stride - .5),
        scaleX: 1.006,
        scaleY: 1.0,
      );

    case KapreAnimationState.attack1:
    case KapreAnimationState.attack2:
    case KapreAnimationState.hit:
    case KapreAnimationState.summon:
    case KapreAnimationState.defeat:
    case KapreAnimationState.victory:
      return const KapreMotionSample(
        x: 0,
        y: 0,
        rotation: 0,
        scaleX: 1,
        scaleY: 1,
      );
  }
}
