import 'tikbalang_animation_runtime.dart';

enum TikbalangBaseAnimationState {
  idle,
  alert,
  move,
}

class TikbalangBaseAnimationContract {
  const TikbalangBaseAnimationContract({
    required this.duration,
  });

  final Duration duration;
}

const tikbalangBaseAnimationContracts =
    <TikbalangBaseAnimationState, TikbalangBaseAnimationContract>{
  TikbalangBaseAnimationState.idle: TikbalangBaseAnimationContract(
    duration: Duration(milliseconds: 1500),
  ),
  TikbalangBaseAnimationState.alert: TikbalangBaseAnimationContract(
    duration: Duration(milliseconds: 720),
  ),
  TikbalangBaseAnimationState.move: TikbalangBaseAnimationContract(
    duration: Duration(milliseconds: 980),
  ),
};

TikbalangAnimationState _upgrade(TikbalangBaseAnimationState state) =>
    switch (state) {
      TikbalangBaseAnimationState.idle => TikbalangAnimationState.idle,
      TikbalangBaseAnimationState.alert => TikbalangAnimationState.alert,
      TikbalangBaseAnimationState.move => TikbalangAnimationState.move,
    };

String tikbalangBasePoseName(
  TikbalangBaseAnimationState state,
  double progress,
) =>
    tikbalangPoseName(_upgrade(state), progress);

class TikbalangBaseMotion {
  const TikbalangBaseMotion({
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

TikbalangBaseMotion sampleTikbalangBaseMotion(
  TikbalangBaseAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final motion = sampleTikbalangMotion(
    _upgrade(state),
    progress,
    facesRight: facesRight,
    reduceMotion: reduceMotion,
  );

  return TikbalangBaseMotion(
    x: motion.x,
    y: motion.y,
    rotation: motion.rotation,
    scaleX: motion.scaleX,
    scaleY: motion.scaleY,
  );
}
