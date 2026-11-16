import 'package:flutter/foundation.dart';

enum BeingAnimationEvent { impact, release }

@immutable
class BeingAnimationContract {
  const BeingAnimationContract({
    required this.duration,
    required this.frameCount,
    this.impactProgress,
    this.releaseProgress,
  })  : assert(frameCount > 0),
        assert(impactProgress == null ||
            (impactProgress >= 0 && impactProgress <= 1)),
        assert(releaseProgress == null ||
            (releaseProgress >= 0 && releaseProgress <= 1));

  final Duration duration;
  final int frameCount;
  final double? impactProgress;
  final double? releaseProgress;

  double? progressFor(BeingAnimationEvent event) => switch (event) {
        BeingAnimationEvent.impact => impactProgress,
        BeingAnimationEvent.release => releaseProgress,
      };
}

@immutable
class BeingMotionSample {
  const BeingMotionSample({
    this.x = 0,
    this.y = 0,
    this.rotation = 0,
    this.scaleX = 1,
    this.scaleY = 1,
  });

  final double x;
  final double y;
  final double rotation;
  final double scaleX;
  final double scaleY;
}

/// Directional art is explicit so right- and left-facing Suroy figures can be
/// constructed independently instead of mirroring a flattened image.
@immutable
class BeingDirectionalVisualProfile {
  const BeingDirectionalVisualProfile({
    required this.beingId,
    required this.rightFramePrefix,
    required this.leftFramePrefix,
    required this.rightOccupiedHexScale,
    required this.leftOccupiedHexScale,
    required this.rightPivotX,
    required this.rightPivotY,
    required this.leftPivotX,
    required this.leftPivotY,
  })  : assert(rightOccupiedHexScale > 0),
        assert(leftOccupiedHexScale > 0),
        assert(rightPivotX >= 0 && rightPivotX <= 1),
        assert(rightPivotY >= 0 && rightPivotY <= 1),
        assert(leftPivotX >= 0 && leftPivotX <= 1),
        assert(leftPivotY >= 0 && leftPivotY <= 1);

  final String beingId;
  final String rightFramePrefix;
  final String leftFramePrefix;
  final double rightOccupiedHexScale;
  final double leftOccupiedHexScale;
  final double rightPivotX;
  final double rightPivotY;
  final double leftPivotX;
  final double leftPivotY;

  String framePrefix({required bool facesRight}) =>
      facesRight ? rightFramePrefix : leftFramePrefix;

  String frameAsset({
    required bool facesRight,
    required int frameIndex,
    String extension = 'png',
  }) {
    assert(frameIndex >= 0);
    return '${framePrefix(facesRight: facesRight)}${frameIndex.toString().padLeft(2, '0')}.$extension';
  }

  double occupiedHexScale({required bool facesRight}) =>
      facesRight ? rightOccupiedHexScale : leftOccupiedHexScale;
  double pivotX({required bool facesRight}) =>
      facesRight ? rightPivotX : leftPivotX;
  double pivotY({required bool facesRight}) =>
      facesRight ? rightPivotY : leftPivotY;
}
