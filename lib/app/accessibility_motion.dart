import 'package:flutter/material.dart';

/// Central presentation policy for the app preference and the platform's
/// Reduce Motion setting. Gameplay state must never depend on this policy.
abstract final class AccessibilityMotion {
  static bool reduce(BuildContext context)=>
      MediaQuery.maybeOf(context)?.disableAnimations??false;

  static Duration duration(
    BuildContext context,
    Duration standard, {
    Duration reduced=Duration.zero,
  })=>reduce(context)?reduced:standard;

  static double progress(
    BuildContext context,
    double animated, {
    double reduced=1,
  })=>reduce(context)?reduced:animated;

  /// Completes essential state feedback without animated travel.
  static void playOrComplete(
    AnimationController controller, {
    required bool reduceMotion,
  }){
    if(reduceMotion){
      controller.value=0;
      controller.value=1;
    }else{
      controller.forward(from:0);
    }
  }
}
