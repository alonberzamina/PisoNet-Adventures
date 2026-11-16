import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'being_animation_framework.dart';

enum DuwendeAnimationState {
  summon,
  idle,
  alert,
  move,
  pitikBato,
  punso,
  tabiTabiPo,
  hit,
  defeat,
  victory,
}

const Map<DuwendeAnimationState, BeingAnimationContract>
    duwendeAnimationContracts = <DuwendeAnimationState, BeingAnimationContract>{
  DuwendeAnimationState.summon:
      BeingAnimationContract(duration: Duration(milliseconds: 1100), frameCount: 5),
  DuwendeAnimationState.idle:
      BeingAnimationContract(duration: Duration(milliseconds: 2600), frameCount: 4),
  DuwendeAnimationState.alert:
      BeingAnimationContract(duration: Duration(milliseconds: 520), frameCount: 2),
  DuwendeAnimationState.move:
      BeingAnimationContract(duration: Duration(milliseconds: 760), frameCount: 5),
  DuwendeAnimationState.pitikBato: BeingAnimationContract(
    duration: Duration(milliseconds: 880),
    frameCount: 7,
    releaseProgress: .48,
    impactProgress: .68,
  ),
  DuwendeAnimationState.punso: BeingAnimationContract(
    duration: Duration(milliseconds: 1180),
    frameCount: 7,
    releaseProgress: .56,
  ),
  DuwendeAnimationState.tabiTabiPo: BeingAnimationContract(
    duration: Duration(milliseconds: 1320),
    frameCount: 7,
    releaseProgress: .62,
  ),
  DuwendeAnimationState.hit:
      BeingAnimationContract(duration: Duration(milliseconds: 420), frameCount: 3),
  DuwendeAnimationState.defeat:
      BeingAnimationContract(duration: Duration(milliseconds: 1200), frameCount: 6),
  DuwendeAnimationState.victory:
      BeingAnimationContract(duration: Duration(milliseconds: 1500), frameCount: 5),
};

BeingMotionSample sampleDuwendeMotion(
  DuwendeAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  if (reduceMotion) return const BeingMotionSample();
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;
  final pulse = math.sin(t * math.pi);
  switch (state) {
    case DuwendeAnimationState.idle:
      final breathe = .5 - .5 * math.cos(t * math.pi * 2);
      return BeingMotionSample(y: -.010 * breathe, scaleY: 1 + .014 * breathe);
    case DuwendeAnimationState.alert:
      return const BeingMotionSample(y: -.018, scaleX: 1.02, scaleY: .98);
    case DuwendeAnimationState.move:
      return BeingMotionSample(
        y: -.020 * math.sin(t * math.pi * 4).abs(),
        rotation: direction * .018 * math.sin(t * math.pi * 4),
      );
    case DuwendeAnimationState.pitikBato:
      return BeingMotionSample(
        x: direction * .085 * pulse,
        rotation: direction * .075 * pulse,
        scaleX: 1 + .035 * pulse,
      );
    case DuwendeAnimationState.punso:
      return BeingMotionSample(
        y: .025 * pulse,
        scaleX: 1 + .055 * pulse,
        scaleY: 1 - .065 * pulse,
      );
    case DuwendeAnimationState.tabiTabiPo:
      return BeingMotionSample(
        y: -.038 * pulse,
        scaleX: 1 + .025 * pulse,
        scaleY: 1 + .035 * pulse,
      );
    case DuwendeAnimationState.hit:
      return BeingMotionSample(
        x: -direction * .055 * pulse,
        rotation: -direction * .05 * pulse,
      );
    case DuwendeAnimationState.summon:
      return BeingMotionSample(
        y: .075 * (1 - Curves.easeOutCubic.transform(t)),
        scaleX: .78 + .22 * Curves.easeOutBack.transform(t),
        scaleY: .62 + .38 * Curves.easeOutCubic.transform(t),
      );
    case DuwendeAnimationState.defeat:
      return BeingMotionSample(
        y: .16 * Curves.easeInCubic.transform(t),
        rotation: direction * .10 * t,
        scaleY: 1 - .34 * t,
      );
    case DuwendeAnimationState.victory:
      return BeingMotionSample(
        y: -.032 * pulse,
        rotation: direction * .025 * math.sin(t * math.pi * 2),
      );
  }
}
