import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'being_animation_framework.dart';

enum AswangAnimationState {
  summon,
  idle,
  alert,
  move,
  kalmot,
  tikTik,
  hit,
  defeat,
  victory,
}

const aswangKalmotEffectKey = ValueKey<String>('aswang_kalmot_slashes');
const aswangTikTikEffectKey = ValueKey<String>('aswang_tik_tik_call');

const aswangDirectionalVisualProfile=BeingDirectionalVisualProfile(
  beingId:'aswang',
  rightFramePrefix:'assets/beings/aswang_atlas/aswang_right_',
  leftFramePrefix:'assets/beings/aswang_atlas/aswang_left_',
  rightOccupiedHexScale:1,
  leftOccupiedHexScale:1,
  rightPivotX:.5,
  rightPivotY:1,
  leftPivotX:.5,
  leftPivotY:1,
);

const Map<AswangAnimationState, BeingAnimationContract>
    aswangAnimationContracts = <AswangAnimationState, BeingAnimationContract>{
  AswangAnimationState.summon:
      BeingAnimationContract(duration: Duration(milliseconds: 1100), frameCount: 5),
  AswangAnimationState.idle:
      BeingAnimationContract(duration: Duration(milliseconds: 2300), frameCount: 4),
  AswangAnimationState.alert:
      BeingAnimationContract(duration: Duration(milliseconds: 480), frameCount: 2),
  AswangAnimationState.move:
      BeingAnimationContract(duration: Duration(milliseconds: 1080), frameCount: 5),
  AswangAnimationState.kalmot: BeingAnimationContract(
    duration: Duration(milliseconds: 820),
    frameCount: 6,
    impactProgress: .54,
  ),
  AswangAnimationState.tikTik: BeingAnimationContract(
    duration: Duration(milliseconds: 1040),
    frameCount: 7,
    releaseProgress: .34,
    impactProgress: .72,
  ),
  AswangAnimationState.hit:
      BeingAnimationContract(duration: Duration(milliseconds: 420), frameCount: 3),
  AswangAnimationState.defeat:
      BeingAnimationContract(duration: Duration(milliseconds: 1200), frameCount: 6),
  AswangAnimationState.victory:
      BeingAnimationContract(duration: Duration(milliseconds: 1500), frameCount: 5),
};

BeingMotionSample sampleAswangMotion(
  AswangAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  if (reduceMotion) return const BeingMotionSample();
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;
  switch (state) {
    case AswangAnimationState.idle:
      final breath = .5 - .5 * math.cos(t * math.pi * 2);
      return BeingMotionSample(y: -.012 * breath, scaleY: 1 + .012 * breath);
    case AswangAnimationState.alert:
      return const BeingMotionSample(y: -.018, scaleX: 1.018, scaleY: .985);
    case AswangAnimationState.move:
      return BeingMotionSample(y: -.025 * math.sin(t * math.pi * 4));
    case AswangAnimationState.kalmot:
      final lunge = t < .54 ? Curves.easeInCubic.transform(t / .54) :
          1 - Curves.easeOutCubic.transform((t - .54) / .46);
      return BeingMotionSample(
        x: direction * .16 * lunge,
        rotation: direction * .055 * lunge,
        scaleX: 1 + .055 * lunge,
        scaleY: 1 - .035 * lunge,
      );
    case AswangAnimationState.tikTik:
      final strike = t < .45 ? 0.0 : math.sin(((t - .45) / .55) * math.pi);
      return BeingMotionSample(
        x: direction * .11 * strike,
        y: -.025 * strike,
        scaleX: 1 + .035 * strike,
      );
    case AswangAnimationState.hit:
      return BeingMotionSample(
        x: -direction * .06 * math.sin(t * math.pi),
        rotation: -direction * .06 * math.sin(t * math.pi),
      );
    case AswangAnimationState.summon:
      return BeingMotionSample(y: .08 * (1 - Curves.easeOutCubic.transform(t)));
    case AswangAnimationState.defeat:
      return BeingMotionSample(
        y: .18 * Curves.easeInCubic.transform(t),
        rotation: direction * .12 * t,
        scaleY: 1 - .30 * t,
      );
    case AswangAnimationState.victory:
      final rise = math.sin(t * math.pi);
      return BeingMotionSample(y: -.035 * rise, scaleY: 1 + .025 * rise);
  }
}
