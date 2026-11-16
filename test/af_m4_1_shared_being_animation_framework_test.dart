import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_animation_framework.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

void main() {
  test('AF-M4.1 exposes reusable timing and event-marker contracts', () {
    const contract = BeingAnimationContract(
      duration: Duration(milliseconds: 900),
      frameCount: 9,
      impactProgress: .56,
      releaseProgress: .72,
    );
    expect(contract.duration, const Duration(milliseconds: 900));
    expect(contract.frameCount, 9);
    expect(contract.progressFor(BeingAnimationEvent.impact), .56);
    expect(contract.progressFor(BeingAnimationEvent.release), .72);
  });

  test('AF-M4.1 keeps directional art explicit instead of mirroring', () {
    const profile = BeingDirectionalVisualProfile(
      beingId: 'sample_being',
      rightFramePrefix: 'assets/sample/maya_right_',
      leftFramePrefix: 'assets/sample/diego_left_',
      rightOccupiedHexScale: .53,
      leftOccupiedHexScale: .51,
      rightPivotX: .48,
      rightPivotY: .88,
      leftPivotX: .52,
      leftPivotY: .88,
    );
    expect(profile.frameAsset(facesRight: true, frameIndex: 3),
        'assets/sample/maya_right_03.png');
    expect(profile.frameAsset(facesRight: false, frameIndex: 3),
        'assets/sample/diego_left_03.png');
    expect(profile.occupiedHexScale(facesRight: true), .53);
    expect(profile.occupiedHexScale(facesRight: false), .51);
    expect(profile.pivotX(facesRight: true), .48);
    expect(profile.pivotX(facesRight: false), .52);
    expect(profile.pivotY(facesRight: true), .88);
  });

  test('AF-M4.1 adapts Tiyanak without changing its public contracts', () {
    final kagat = tiyanakAnimationContracts[TiyanakAnimationState.kagat]!;
    final tae = tiyanakAnimationContracts[TiyanakAnimationState.taeThrow]!;
    final bakho = tiyanakAnimationContracts[TiyanakAnimationState.cry]!;
    final sample = sampleTiyanakMotion(
      TiyanakAnimationState.idle,
      .5,
      facesRight: true,
    );
    expect(kagat, isA<BeingAnimationContract>());
    expect(sample, isA<BeingMotionSample>());
    expect(tiyanakPhysicalDeviceTempo, 1.25);
    expect(kagat.duration, const Duration(milliseconds: 900));
    expect(kagat.impactProgress, .56);
    expect(tae.duration, const Duration(milliseconds: 1050));
    expect(tae.releaseProgress, .58);
    expect(bakho.duration, const Duration(milliseconds: 1800));
    expect(bakho.releaseProgress, .52);
  });

  test('AF-M4.1 preserves certified Court source contracts', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(art, contains("final tiyanakFrameDirection=_facesRight?'right':'left'"));
    expect(art, contains("'tiyanak_tae_\$tiyanakFrameDirection'"));
    expect(art, contains('repeat(reverse: true)'));
  });
}
