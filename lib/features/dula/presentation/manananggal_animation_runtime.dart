import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'being_animation_framework.dart';
import 'manananggal_dagit_presentation.dart';

enum ManananggalAnimationState {
  summon,
  idle,
  alert,
  move,
  dagit,
  hagupit,
  pagaspas,
  hit,
  defeat,
  victory,
}

const Map<ManananggalAnimationState, BeingAnimationContract>
    manananggalAnimationContracts =
    <ManananggalAnimationState, BeingAnimationContract>{
  ManananggalAnimationState.summon:
      BeingAnimationContract(duration: Duration(milliseconds: 1180), frameCount: 6),
  ManananggalAnimationState.idle:
      BeingAnimationContract(duration: Duration(milliseconds: 2500), frameCount: 4),
  ManananggalAnimationState.alert:
      BeingAnimationContract(duration: Duration(milliseconds: 500), frameCount: 2),
  ManananggalAnimationState.move:
      BeingAnimationContract(duration: Duration(milliseconds: 860), frameCount: 6),
  ManananggalAnimationState.dagit: BeingAnimationContract(
    duration: Duration(milliseconds: 900),
    frameCount: 7,
    impactProgress: .58,
  ),
  ManananggalAnimationState.hagupit: BeingAnimationContract(
    duration: Duration(milliseconds: 1080),
    frameCount: 7,
    releaseProgress: .40,
    impactProgress: .68,
  ),
  ManananggalAnimationState.pagaspas: BeingAnimationContract(
    duration: Duration(milliseconds: 1320),
    frameCount: 8,
    releaseProgress: .56,
  ),
  ManananggalAnimationState.hit:
      BeingAnimationContract(duration: Duration(milliseconds: 440), frameCount: 3),
  ManananggalAnimationState.defeat:
      BeingAnimationContract(duration: Duration(milliseconds: 1280), frameCount: 6),
  ManananggalAnimationState.victory:
      BeingAnimationContract(duration: Duration(milliseconds: 1560), frameCount: 5),
};

BeingMotionSample sampleManananggalMotion(
  ManananggalAnimationState state,
  double progress, {
  required bool facesRight,
  String? bodyPart,
  bool reduceMotion = false,
}) {
  if (reduceMotion) return const BeingMotionSample();
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;
  final pulse = math.sin(t * math.pi);
  final isLower = bodyPart == 'lower';

  // The lower body is gameplay-anchored and cannot move or attack. It still
  // receives restrained summon/idle/hit/defeat motion so the shared-HP body
  // reads as alive without implying an illegal action.
  if (isLower) {
    switch (state) {
      case ManananggalAnimationState.summon:
        final reveal = Curves.easeOutCubic.transform(t);
        return BeingMotionSample(
          y: .045 * (1 - reveal),
          scaleX: .88 + .12 * reveal,
          scaleY: .72 + .28 * reveal,
        );
      case ManananggalAnimationState.idle:
        final settle = math.sin(t * math.pi * 2);
        return BeingMotionSample(
          y: -.004 * settle.abs(),
          rotation: direction * .004 * settle,
        );
      case ManananggalAnimationState.alert:
        return const BeingMotionSample(scaleX: 1.01, scaleY: .99);
      case ManananggalAnimationState.hit:
        return BeingMotionSample(
          x: -direction * .025 * pulse,
          rotation: -direction * .025 * pulse,
        );
      case ManananggalAnimationState.defeat:
        return BeingMotionSample(
          y: .10 * Curves.easeInCubic.transform(t),
          scaleY: 1 - .30 * t,
        );
      case ManananggalAnimationState.victory:
        return BeingMotionSample(y: -.008 * pulse);
      case ManananggalAnimationState.move:
      case ManananggalAnimationState.dagit:
      case ManananggalAnimationState.hagupit:
      case ManananggalAnimationState.pagaspas:
        return const BeingMotionSample();
    }
  }

  switch (state) {
    case ManananggalAnimationState.idle:
      final wing = math.sin(t * math.pi * 2);
      return BeingMotionSample(
        y: -.022 * (.5 + .5 * wing),
        rotation: direction * .010 * wing,
        scaleY: 1 + .012 * wing.abs(),
      );
    case ManananggalAnimationState.alert:
      return const BeingMotionSample(y: -.025, scaleX: 1.02, scaleY: .985);
    case ManananggalAnimationState.move:
      final wing = math.sin(t * math.pi * 4);
      return BeingMotionSample(
        x: direction * .025 * math.sin(t * math.pi),
        y: -.045 * pulse - .010 * wing.abs(),
        rotation: direction * .018 * wing,
      );
    case ManananggalAnimationState.dagit:
      return sampleManananggalDagitMotion(
        t,
        facesRight: facesRight,
        reduceMotion: reduceMotion,
      );
    case ManananggalAnimationState.hagupit:
      final lash = math.sin(t * math.pi * 2);
      return BeingMotionSample(
        x: direction * .075 * pulse,
        y: -.018 * pulse,
        rotation: direction * .065 * lash,
        scaleX: 1 + .025 * pulse,
      );
    case ManananggalAnimationState.pagaspas:
      final beat = math.sin(t * math.pi * 4).abs();
      return BeingMotionSample(
        y: -.065 * pulse,
        rotation: direction * .018 * math.sin(t * math.pi * 2),
        scaleX: 1 + .075 * pulse + .018 * beat,
        scaleY: 1 + .045 * pulse,
      );
    case ManananggalAnimationState.hit:
      return BeingMotionSample(
        x: -direction * .065 * pulse,
        y: .012 * pulse,
        rotation: -direction * .055 * pulse,
      );
    case ManananggalAnimationState.summon:
      final reveal = Curves.easeOutCubic.transform(t);
      return BeingMotionSample(
        y: .12 * (1 - reveal),
        scaleX: .72 + .28 * reveal,
        scaleY: .58 + .42 * reveal,
      );
    case ManananggalAnimationState.defeat:
      return BeingMotionSample(
        y: .20 * Curves.easeInCubic.transform(t),
        rotation: direction * .15 * t,
        scaleY: 1 - .36 * t,
      );
    case ManananggalAnimationState.victory:
      return BeingMotionSample(
        y: -.045 * pulse,
        scaleX: 1 + .025 * pulse,
        scaleY: 1 + .035 * pulse,
      );
  }
}
