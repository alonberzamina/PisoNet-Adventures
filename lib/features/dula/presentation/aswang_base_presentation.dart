
import 'dart:math' as math;

import 'aswang_animation_runtime.dart';

class AswangBasePresentation {
  const AswangBasePresentation({
    required this.frameIndex,
    required this.x,
    required this.y,
    required this.rotation,
    required this.scaleX,
    required this.scaleY,
  });

  final int frameIndex;
  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
}

AswangBasePresentation sampleAswangBasePresentation(
  AswangAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;

  if (reduceMotion) {
    return AswangBasePresentation(
      frameIndex: switch (state) {
        AswangAnimationState.idle => 0,
        AswangAnimationState.alert => 1,
        AswangAnimationState.move => 2,
        _ => 0,
      },
      x: 0,
      y: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
    );
  }

  switch (state) {
    case AswangAnimationState.idle:
      // Stronger breathing and a short watchful rise.
      final breath = .5 - .5 * math.cos(t * math.pi * 2);
      final watch = t >= .52 && t < .72
          ? math.sin(((t - .52) / .20) * math.pi).clamp(0.0, 1.0)
          : 0.0;
      final frame = watch > .18 ? 1 : 0;

      return AswangBasePresentation(
        frameIndex: frame,
        x: -direction * (.010 * watch),
        y: -.018 * breath - .012 * watch,
        rotation: -direction * (.020 * watch),
        scaleX: 1 + .014 * breath + .010 * watch,
        scaleY: 1 + .020 * breath - .010 * watch,
      );

    case AswangAnimationState.alert:
      final pulse = math.sin(t * math.pi).clamp(0.0, 1.0);
      return AswangBasePresentation(
        frameIndex: 1,
        x: direction * .010 * pulse,
        y: -.026 - .008 * pulse,
        rotation: direction * .022 * pulse,
        scaleX: 1.035 + .010 * pulse,
        scaleY: .972 - .006 * pulse,
      );

    case AswangAnimationState.move:
      // Five-beat stalking cycle using only existing canonical frames:
      // 00 crouch -> 02 reach -> 01 transfer -> 02 second reach -> 00 settle.
      final frame = t < .14
          ? 0
          : t < .38
              ? 2
              : t < .60
                  ? 1
                  : t < .84
                      ? 2
                      : 0;

      final step = math.sin(t * math.pi * 2);
      final crouch = .5 - .5 * math.cos(t * math.pi * 2);
      final lunge = t < .5
          ? math.sin((t / .5) * math.pi).clamp(0.0, 1.0)
          : math.sin(((t - .5) / .5) * math.pi).clamp(0.0, 1.0);

      return AswangBasePresentation(
        frameIndex: frame,
        x: direction * (.042 * step + .024 * lunge),
        y: -.034 * crouch - .014 * lunge,
        rotation: direction * (.040 * step + .020 * lunge),
        scaleX: 1 + .034 * crouch + .018 * lunge,
        scaleY: 1 - .027 * crouch - .012 * lunge,
      );

    default:
      return const AswangBasePresentation(
        frameIndex: 0,
        x: 0,
        y: 0,
        rotation: 0,
        scaleX: 1,
        scaleY: 1,
      );
  }
}
