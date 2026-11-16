enum TikbalangAnimationState {
  idle,
  alert,
  move,
  attack1,
  attack2,
  special,
  hit,
  summon,
  defeat,
  victory,
}

class TikbalangAnimationContract {
  const TikbalangAnimationContract({
    required this.duration,
  });

  final Duration duration;
}

const tikbalangAnimationContracts =
    <TikbalangAnimationState, TikbalangAnimationContract>{
  TikbalangAnimationState.idle: TikbalangAnimationContract(
    duration: Duration(milliseconds: 1500),
  ),
  TikbalangAnimationState.alert: TikbalangAnimationContract(
    duration: Duration(milliseconds: 720),
  ),
  TikbalangAnimationState.move: TikbalangAnimationContract(
    duration: Duration(milliseconds: 980),
  ),
};

bool tikbalangUsesProductionBaseFrame(TikbalangAnimationState state) =>
    switch (state) {
      TikbalangAnimationState.idle ||
      TikbalangAnimationState.alert ||
      TikbalangAnimationState.move => true,
      _ => false,
    };

String tikbalangPoseName(
  TikbalangAnimationState state,
  double progress,
) {
  final t = progress.clamp(0.0, 1.0);

  return switch (state) {
    TikbalangAnimationState.idle =>
      t < .34
          ? 'idle_1'
          : t < .67
          ? 'idle_2'
          : 'idle_3',
    TikbalangAnimationState.alert => 'alert',
    TikbalangAnimationState.move =>
      t < .34
          ? 'move_1'
          : t < .67
          ? 'move_2'
          : 'move_3',
    _ => 'idle_1',
  };
}

class TikbalangMotion {
  const TikbalangMotion({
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

TikbalangMotion sampleTikbalangMotion(
  TikbalangAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  if (reduceMotion || !tikbalangUsesProductionBaseFrame(state)) {
    return const TikbalangMotion(
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
    );
  }

  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  return switch (state) {
    TikbalangAnimationState.idle => () {
        final wave = .5 - (.5 - t).abs();
        return TikbalangMotion(
          x: direction * (t - .5) * .014,
          y: -.018 * wave,
          rotation: direction * (t - .5) * .016,
          scaleX: 1 + .010 * wave,
          scaleY: 1 - .006 * wave,
        );
      }(),
    TikbalangAnimationState.alert => TikbalangMotion(
        x: direction * .012,
        y: -.020,
        rotation: direction * -.020,
        scaleX: 1.025,
        scaleY: .990,
      ),
    TikbalangAnimationState.move => () {
        final stride = t < .5 ? t / .5 : (1 - t) / .5;
        return TikbalangMotion(
          x: direction * (.015 + .025 * t),
          y: -.050 * stride,
          rotation: direction * (-.025 + .050 * t),
          scaleX: 1 + .020 * stride,
          scaleY: 1 - .025 * stride,
        );
      }(),
    _ => const TikbalangMotion(
        x: 0,
        y: 0,
        rotation: 0,
        scaleX: 1,
        scaleY: 1,
      ),
  };
}
