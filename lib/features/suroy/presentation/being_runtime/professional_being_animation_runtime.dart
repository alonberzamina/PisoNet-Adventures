import 'package:flutter/foundation.dart';

enum ProfessionalBeingMotion {
  summon,
  idle,
  alert,
  move,
  attack,
  hit,
  defeat,
  victory,
}

enum SuroyBeingFacing { right, left }

@immutable
class ProfessionalBeingVisualProfile {
  const ProfessionalBeingVisualProfile({
    required this.beingId,
    required this.occupiedHexScale,
    this.rightPivotX = .5,
    this.rightPivotY = 1,
    this.leftPivotX = .5,
    this.leftPivotY = 1,
    this.idleDuration = const Duration(milliseconds: 2400),
  })  : assert(occupiedHexScale > 0 && occupiedHexScale <= 1),
        assert(rightPivotX >= 0 && rightPivotX <= 1),
        assert(rightPivotY >= 0 && rightPivotY <= 1),
        assert(leftPivotX >= 0 && leftPivotX <= 1),
        assert(leftPivotY >= 0 && leftPivotY <= 1);

  final String beingId;
  final double occupiedHexScale;
  final double rightPivotX;
  final double rightPivotY;
  final double leftPivotX;
  final double leftPivotY;
  final Duration idleDuration;

  double pivotX(SuroyBeingFacing facing) =>
      facing == SuroyBeingFacing.right ? rightPivotX : leftPivotX;

  double pivotY(SuroyBeingFacing facing) =>
      facing == SuroyBeingFacing.right ? rightPivotY : leftPivotY;
}

abstract final class ProfessionalBeingAnimationRuntime {
  static const int maxSimultaneousTransientEffects = 3;

  static const Duration summonDuration = Duration(milliseconds: 1100);
  static const Duration moveDuration = Duration(milliseconds: 760);
  static const Duration attackDuration = Duration(milliseconds: 820);
  static const Duration hitDuration = Duration(milliseconds: 420);
  static const Duration defeatDuration = Duration(milliseconds: 1200);
  static const Duration victoryDuration = Duration(milliseconds: 1500);

  static const Map<String, ProfessionalBeingVisualProfile> profiles =
      <String, ProfessionalBeingVisualProfile>{
    'tiyanak': ProfessionalBeingVisualProfile(
      beingId: 'tiyanak',
      occupiedHexScale: .60,
      idleDuration: Duration(milliseconds: 3100),
    ),
    'duwende': ProfessionalBeingVisualProfile(
      beingId: 'duwende',
      occupiedHexScale: .60,
      idleDuration: Duration(milliseconds: 2600),
    ),
    'aswang': ProfessionalBeingVisualProfile(
      beingId: 'aswang',
      occupiedHexScale: .82,
      idleDuration: Duration(milliseconds: 2300),
    ),
    'sirena': ProfessionalBeingVisualProfile(
      beingId: 'sirena',
      occupiedHexScale: .82,
      idleDuration: Duration(milliseconds: 2800),
    ),
    'manananggal': ProfessionalBeingVisualProfile(
      beingId: 'manananggal',
      occupiedHexScale: .88,
      idleDuration: Duration(milliseconds: 2500),
    ),
    'tikbalang': ProfessionalBeingVisualProfile(
      beingId: 'tikbalang',
      occupiedHexScale: .95,
      idleDuration: Duration(milliseconds: 2700),
    ),
    'kapre': ProfessionalBeingVisualProfile(
      beingId: 'kapre',
      occupiedHexScale: 1,
      idleDuration: Duration(milliseconds: 3200),
    ),
  };

  static ProfessionalBeingVisualProfile profileFor(String beingId) =>
      profiles[beingId] ??
      ProfessionalBeingVisualProfile(
        beingId: beingId,
        occupiedHexScale: .84,
      );

  static SuroyBeingFacing facingForDirection({required bool facesRight}) =>
      facesRight ? SuroyBeingFacing.right : SuroyBeingFacing.left;

  static Duration durationFor(
    String beingId,
    ProfessionalBeingMotion motion,
  ) => switch (motion) {
        ProfessionalBeingMotion.summon => summonDuration,
        ProfessionalBeingMotion.idle => profileFor(beingId).idleDuration,
        ProfessionalBeingMotion.alert => const Duration(milliseconds: 480),
        ProfessionalBeingMotion.move => moveDuration,
        ProfessionalBeingMotion.attack => attackDuration,
        ProfessionalBeingMotion.hit => hitDuration,
        ProfessionalBeingMotion.defeat => defeatDuration,
        ProfessionalBeingMotion.victory => victoryDuration,
      };

  /// Reduced Motion keeps gameplay events immediate and deterministic.
  /// Essential state changes resolve at their final frame; idle motion stops.
  static double presentationProgress({
    required double animatedProgress,
    required bool reduceMotion,
    required ProfessionalBeingMotion motion,
  }) {
    if (!reduceMotion) return animatedProgress.clamp(0, 1).toDouble();
    return motion == ProfessionalBeingMotion.idle ? 0 : 1;
  }
}
