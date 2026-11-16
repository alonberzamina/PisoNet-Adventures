import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'being_animation_framework.dart';

enum TiyanakAnimationState {
  idle,
  summon,
  alert,
  moveNormal,
  kagat,
  taeThrow,
  cry,
  hitLight,
  hitHeavy,
  defeat,
  victory,
}

const double tiyanakPhysicalDeviceTempo=1.25;

Duration tiyanakActiveDuration(int baseMilliseconds)=>Duration(
  milliseconds:(baseMilliseconds*tiyanakPhysicalDeviceTempo).round(),
);

@immutable
class TiyanakAnimationContract extends BeingAnimationContract {
  const TiyanakAnimationContract({
    required super.duration,
    required super.frameCount,
    super.impactProgress,
    super.releaseProgress,
  });
}

final tiyanakAnimationContracts = <TiyanakAnimationState, TiyanakAnimationContract>{
  TiyanakAnimationState.idle: const TiyanakAnimationContract(
    duration: Duration(milliseconds: 3200),
    frameCount: 38,
  ),
  TiyanakAnimationState.summon: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(1600),
    frameCount: 5,
    releaseProgress: .72,
  ),
  TiyanakAnimationState.alert: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(520),
    frameCount: 6,
  ),
  TiyanakAnimationState.moveNormal: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(700),
    frameCount: 8,
  ),
  TiyanakAnimationState.kagat: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(720),
    frameCount: 9,
    impactProgress: .56,
  ),
  TiyanakAnimationState.taeThrow: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(840),
    frameCount: 6,
    releaseProgress: .58,
  ),
  TiyanakAnimationState.cry: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(1440),
    frameCount: 5,
    releaseProgress: .52,
  ),
  TiyanakAnimationState.hitLight: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(320),
    frameCount: 4,
  ),
  TiyanakAnimationState.hitHeavy: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(520),
    frameCount: 5,
  ),
  TiyanakAnimationState.defeat: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(1120),
    frameCount: 5,
  ),
  TiyanakAnimationState.victory: TiyanakAnimationContract(
    duration: tiyanakActiveDuration(1440),
    frameCount: 5,
  ),
};

@immutable
class TiyanakMotionSample extends BeingMotionSample {
  const TiyanakMotionSample({
    super.x,
    super.y,
    super.rotation,
    super.scaleX,
    super.scaleY,
  });
}

/// AF-M2.1 procedural fallback. The same state contract can drive transparent
/// atlas frames later without changing Court gameplay or animation triggers.
TiyanakMotionSample sampleTiyanakMotion(
  TiyanakAnimationState state,
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  final t = progress.clamp(0.0, 1.0);
  final direction = facesRight ? 1.0 : -1.0;
  if (reduceMotion) {
    return switch (state) {
      TiyanakAnimationState.kagat => TiyanakMotionSample(x: direction * .025),
      TiyanakAnimationState.taeThrow => TiyanakMotionSample(x: direction * .015),
      TiyanakAnimationState.cry => const TiyanakMotionSample(scaleY: .98),
      TiyanakAnimationState.hitLight => TiyanakMotionSample(x: -direction * .02),
      TiyanakAnimationState.hitHeavy => TiyanakMotionSample(x: -direction * .03),
      TiyanakAnimationState.defeat => const TiyanakMotionSample(
          y: .10,
          scaleX: 1.06,
          scaleY: .64,
        ),
      TiyanakAnimationState.victory => const TiyanakMotionSample(),
      _ => const TiyanakMotionSample(),
    };
  }
  return switch (state) {
    TiyanakAnimationState.idle => t < .68
        ? const TiyanakMotionSample()
        : TiyanakMotionSample(
            y: -math.sin(((t - .68) / .32) * math.pi) * .018,
            rotation: math.sin(((t - .68) / .32) * math.pi * 2) * .012,
          ),
    TiyanakAnimationState.summon => t < .24
        ? const TiyanakMotionSample(
            y: .08,
            scaleX: .72,
            scaleY: .34,
          )
        : t < .58
            ? TiyanakMotionSample(
                y: .08 * (1 - ((t - .24) / .34)),
                scaleX: .72 + ((t - .24) / .34) * .25,
                scaleY: .34 + ((t - .24) / .34) * .61,
              )
            : t < .76
                ? TiyanakMotionSample(
                    y: -math.sin(((t - .58) / .18) * math.pi) * .035,
                    rotation: direction *
                        math.sin(((t - .58) / .18) * math.pi) * .018,
                    scaleX: .97 + ((t - .58) / .18) * .04,
                    scaleY: .95 + ((t - .58) / .18) * .07,
                  )
                : TiyanakMotionSample(
                    y: -.012 * (1 - ((t - .76) / .24)),
                    scaleX: 1.01 - ((t - .76) / .24) * .01,
                    scaleY: 1.02 - ((t - .76) / .24) * .02,
                  ),
    TiyanakAnimationState.alert => TiyanakMotionSample(
        y: -math.sin(t * math.pi) * .025,
        scaleY: 1 - math.sin(t * math.pi) * .025,
      ),
    TiyanakAnimationState.moveNormal => TiyanakMotionSample(
        x: direction * math.sin(t * math.pi * 2) * .018,
        y: math.sin(t * math.pi * 2).abs() * .012,
        rotation: direction * math.sin(t * math.pi * 4) * .018,
        scaleY: 1 - math.sin(t * math.pi).abs() * .035,
      ),
    TiyanakAnimationState.kagat => t < .34
        ? TiyanakMotionSample(
            x: -direction * (t / .34) * .035,
            y: (t / .34) * .025,
            scaleX: 1 - (t / .34) * .035,
            scaleY: 1 - (t / .34) * .08,
          )
        : t < .58
            ? TiyanakMotionSample(
                x: direction * ((t - .34) / .24) * .28,
                y: .025 - ((t - .34) / .24) * .018,
                rotation: direction * -.045,
                scaleX: 1.035,
                scaleY: .94,
              )
            : TiyanakMotionSample(
                x: direction * .28 * (1 - ((t - .58) / .42)),
                rotation: direction * -.045 * (1 - ((t - .58) / .42)),
              ),
    TiyanakAnimationState.taeThrow => t < .58
        ? TiyanakMotionSample(
            x: -direction * math.sin((t / .58) * math.pi) * .025,
            rotation: -direction * math.sin((t / .58) * math.pi) * .025,
          )
        : TiyanakMotionSample(
            x: direction * math.sin(((t - .58) / .42) * math.pi) * .035,
          ),
    TiyanakAnimationState.cry => t < .22
        ? const TiyanakMotionSample()
        : t < .46
            ? TiyanakMotionSample(
                y: ((t - .22) / .24) * .035,
                scaleX: 1 - ((t - .22) / .24) * .035,
                scaleY: 1 - ((t - .22) / .24) * .10,
              )
            : t < .58
                ? TiyanakMotionSample(
                    y: .035 - ((t - .46) / .12) * .085,
                    scaleX: .965 + ((t - .46) / .12) * .055,
                    scaleY: .90 + ((t - .46) / .12) * .16,
                  )
                : t < .82
                    ? TiyanakMotionSample(
                        y: -.05 + ((t - .58) / .24) * .018,
                        rotation: direction *
                            math.sin(((t - .58) / .24) * math.pi * 8) *
                            .012,
                        scaleX: 1.02,
                        scaleY: 1.06 - ((t - .58) / .24) * .035,
                      )
                    : TiyanakMotionSample(
                        y: -.032 * (1 - ((t - .82) / .18)),
                        scaleX: 1.02 - ((t - .82) / .18) * .02,
                        scaleY: 1.025 - ((t - .82) / .18) * .025,
                      ),
    TiyanakAnimationState.hitLight => t < .18
        ? TiyanakMotionSample(
            x:-direction*(t/.18)*.085,
            y:(t/.18)*.018,
            rotation:-direction*(t/.18)*.05,
            scaleX:1-(t/.18)*.035,
            scaleY:1-(t/.18)*.07,
          )
        :TiyanakMotionSample(
            x:-direction*.085*(1-((t-.18)/.82)),
            y:.018*(1-((t-.18)/.82)),
            rotation:-direction*.05*(1-((t-.18)/.82)),
            scaleX:.965+((t-.18)/.82)*.035,
            scaleY:.93+((t-.18)/.82)*.07,
          ),
    TiyanakAnimationState.hitHeavy => t < .16
        ?TiyanakMotionSample(
            x:-direction*(t/.16)*.16,
            y:(t/.16)*.045,
            rotation:-direction*(t/.16)*.09,
            scaleX:1-(t/.16)*.08,
            scaleY:1-(t/.16)*.15,
          )
        :t < .48
            ?TiyanakMotionSample(
                x:-direction*.16,
                y:.045,
                rotation:-direction*.09,
                scaleX:.92,
                scaleY:.85,
              )
            :TiyanakMotionSample(
                x:-direction*.16*(1-((t-.48)/.52)),
                y:.045*(1-((t-.48)/.52)),
                rotation:-direction*.09*(1-((t-.48)/.52))+
                    direction*math.sin(((t-.48)/.52)*math.pi*4)*.012,
                scaleX:.92+((t-.48)/.52)*.08,
                scaleY:.85+((t-.48)/.52)*.15,
              ),
    TiyanakAnimationState.defeat => t < .16
        ? TiyanakMotionSample(
            x:-direction*math.sin((t/.16)*math.pi)*.025,
            y:-(t/.16)*.018,
            rotation:-direction*(t/.16)*.025,
          )
        : t < .54
            ? TiyanakMotionSample(
                x:-direction*.018*((t-.16)/.38),
                y:-.018+((t-.16)/.38)*.125,
                rotation:-direction*(.025+((t-.16)/.38)*.055),
                scaleX:1+((t-.16)/.38)*.08,
                scaleY:1-((t-.16)/.38)*.36,
              )
            : TiyanakMotionSample(
                x:-direction*.018,
                y:.107,
                rotation:-direction*.08,
                scaleX:1.08,
                scaleY:.64,
              ),
    TiyanakAnimationState.victory => t < .28
        ? const TiyanakMotionSample()
        : t < .52
            ? TiyanakMotionSample(
                y:-((t-.28)/.24)*.028,
                rotation:direction*((t-.28)/.24)*.018,
                scaleX:1-((t-.28)/.24)*.012,
                scaleY:1+((t-.28)/.24)*.025,
              )
            : t < .76
                ? TiyanakMotionSample(
                    y:-.028,
                    rotation:direction*(.018+
                        math.sin(((t-.52)/.24)*math.pi*3)*.010),
                    scaleX:.988,
                    scaleY:1.025,
                  )
                : TiyanakMotionSample(
                    y:-.028+((t-.76)/.24)*.010,
                    rotation:direction*.018*(1-((t-.76)/.24)),
                    scaleX:.988+((t-.76)/.24)*.012,
                    scaleY:1.025-((t-.76)/.24)*.015,
                  ),
  };
}
