import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'being_animation_framework.dart';

enum SirenaAnimationState {
  summon,
  idle,
  alert,
  move,
  waterTravel,
  buntotHampas,
  flashFlood,
  luringSong,
  hit,
  defeat,
  victory,
}

const Map<SirenaAnimationState, BeingAnimationContract>
    sirenaAnimationContracts = <SirenaAnimationState, BeingAnimationContract>{
  SirenaAnimationState.summon:
      BeingAnimationContract(duration: Duration(milliseconds: 1200), frameCount: 6),
  SirenaAnimationState.idle:
      BeingAnimationContract(duration: Duration(milliseconds: 2800), frameCount: 4),
  SirenaAnimationState.alert:
      BeingAnimationContract(duration: Duration(milliseconds: 520), frameCount: 2),
  SirenaAnimationState.move:
      BeingAnimationContract(duration: Duration(milliseconds: 820), frameCount: 5),
  SirenaAnimationState.waterTravel:
      BeingAnimationContract(duration: Duration(milliseconds: 1040), frameCount: 7),
  SirenaAnimationState.buntotHampas: BeingAnimationContract(
    duration: Duration(milliseconds: 900),
    frameCount: 7,
    impactProgress: .60,
  ),
  SirenaAnimationState.flashFlood: BeingAnimationContract(
    duration: Duration(milliseconds: 1380),
    frameCount: 8,
    releaseProgress: .58,
  ),
  SirenaAnimationState.luringSong: BeingAnimationContract(
    duration: Duration(milliseconds: 1540),
    frameCount: 8,
    releaseProgress: .52,
  ),
  SirenaAnimationState.hit:
      BeingAnimationContract(duration: Duration(milliseconds: 440), frameCount: 3),
  SirenaAnimationState.defeat:
      BeingAnimationContract(duration: Duration(milliseconds: 1250), frameCount: 6),
  SirenaAnimationState.victory:
      BeingAnimationContract(duration: Duration(milliseconds: 1600), frameCount: 5),
};

BeingMotionSample sampleSirenaMotion(
  SirenaAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  if (reduceMotion) return const BeingMotionSample();
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;
  final pulse = math.sin(t * math.pi);
  switch (state) {
    case SirenaAnimationState.idle:
      final float = math.sin(t * math.pi * 2);
      return BeingMotionSample(
        y: -.012 * (.5 + .5 * float),
        rotation: direction * .008 * float,
      );
    case SirenaAnimationState.alert:
      return const BeingMotionSample(y: -.018, scaleX: 1.018, scaleY: .985);
    case SirenaAnimationState.move:
      return BeingMotionSample(
        x: direction * .018 * math.sin(t * math.pi * 2),
        y: -.018 * math.sin(t * math.pi * 2).abs(),
      );
    case SirenaAnimationState.waterTravel:
      return BeingMotionSample(
        x: direction * .045 * math.sin(t * math.pi),
        y: .025 * math.sin(t * math.pi * 2),
        scaleY: 1 - .06 * pulse,
      );
    case SirenaAnimationState.buntotHampas:
      return BeingMotionSample(
        x: direction * .11 * pulse,
        rotation: direction * .15 * math.sin(t * math.pi * 2),
        scaleX: 1 + .04 * pulse,
      );
    case SirenaAnimationState.flashFlood:
      return BeingMotionSample(
        y: -.045 * pulse,
        scaleX: 1 + .035 * pulse,
        scaleY: 1 + .045 * pulse,
      );
    case SirenaAnimationState.luringSong:
      final sway = math.sin(t * math.pi * 2);
      return BeingMotionSample(
        y: -.032 * pulse,
        rotation: direction * .025 * sway,
        scaleX: 1 + .025 * pulse,
      );
    case SirenaAnimationState.hit:
      return BeingMotionSample(
        x: -direction * .065 * pulse,
        rotation: -direction * .055 * pulse,
      );
    case SirenaAnimationState.summon:
      final reveal = Curves.easeOutCubic.transform(t);
      return BeingMotionSample(
        y: .10 * (1 - reveal),
        scaleX: .76 + .24 * reveal,
        scaleY: .52 + .48 * reveal,
      );
    case SirenaAnimationState.defeat:
      return BeingMotionSample(
        y: .18 * Curves.easeInCubic.transform(t),
        rotation: direction * .13 * t,
        scaleY: 1 - .38 * t,
      );
    case SirenaAnimationState.victory:
      return BeingMotionSample(
        y: -.038 * pulse,
        scaleY: 1 + .025 * pulse,
      );
  }
}
