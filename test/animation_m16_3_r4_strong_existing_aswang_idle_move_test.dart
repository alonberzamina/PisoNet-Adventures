
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_animation_runtime.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_base_presentation.dart';

void main() {
  test('M16.3-R4 Idle has visible breathing and watch phase', () {
    final samples = <AswangBasePresentation>[
      for (var i = 0; i <= 20; i++)
        sampleAswangBasePresentation(
          AswangAnimationState.idle,
          i / 20,
          facesRight: true,
        ),
    ];

    expect(samples.map((s) => s.frameIndex).toSet(), containsAll(<int>[0, 1]));

    final minY = samples.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = samples.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final minScaleY =
        samples.map((s) => s.scaleY).reduce((a, b) => a < b ? a : b);
    final maxScaleY =
        samples.map((s) => s.scaleY).reduce((a, b) => a > b ? a : b);

    expect(maxY - minY, greaterThan(.015));
    expect(maxScaleY - minScaleY, greaterThan(.015));
  });

  test('M16.3-R4 Move uses canonical five-beat stalking sequence', () {
    final frames = <int>[
      for (final p in <double>[.05, .24, .48, .70, .92])
        sampleAswangBasePresentation(
          AswangAnimationState.move,
          p,
          facesRight: true,
        ).frameIndex,
    ];

    expect(frames, <int>[0, 2, 1, 2, 0]);
  });

  test('M16.3-R4 Move has strong full-cycle displacement and lean', () {
    final samples = <AswangBasePresentation>[
      for (var i = 0; i <= 40; i++)
        sampleAswangBasePresentation(
          AswangAnimationState.move,
          i / 40,
          facesRight: true,
        ),
    ];

    final minX = samples.map((s) => s.x).reduce((a, b) => a < b ? a : b);
    final maxX = samples.map((s) => s.x).reduce((a, b) => a > b ? a : b);
    final minY = samples.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = samples.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final minRotation =
        samples.map((s) => s.rotation).reduce((a, b) => a < b ? a : b);
    final maxRotation =
        samples.map((s) => s.rotation).reduce((a, b) => a > b ? a : b);

    expect(maxX - minX, greaterThan(.065));
    expect(maxY - minY, greaterThan(.025));
    expect(maxRotation - minRotation, greaterThan(.060));
  });

  test('M16.3-R4 Move mirrors correctly for both owners', () {
    for (final p in <double>[.10, .25, .45, .65, .85]) {
      final right = sampleAswangBasePresentation(
        AswangAnimationState.move,
        p,
        facesRight: true,
      );
      final left = sampleAswangBasePresentation(
        AswangAnimationState.move,
        p,
        facesRight: false,
      );

      expect(right.frameIndex, left.frameIndex);
      expect(right.x, closeTo(-left.x, .0001));
      expect(right.rotation, closeTo(-left.rotation, .0001));
      expect(right.y, closeTo(left.y, .0001));
      expect(right.scaleX, closeTo(left.scaleX, .0001));
      expect(right.scaleY, closeTo(left.scaleY, .0001));
    }
  });

  test('M16.3-R4 uses no replacement PNG assets', () {
    expect(
      Directory('assets/beings/aswang_production_atlas').existsSync(),
      isFalse,
    );
  });

  test('M16.3-R4 preserves later Aswang state mappings', () {
    final renderer = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(renderer, contains('AswangAnimationState.kalmot=>'));
    expect(renderer, contains('AswangAnimationState.tikTik=>'));
    expect(renderer, contains('AswangAnimationState.hit=>7'));
    expect(renderer, contains('AswangAnimationState.defeat=>8'));
    expect(renderer, contains('AswangAnimationState.victory=>1'));
    expect(renderer, contains('widget.balatKayoActive'));
  });

  test('M16.3-R4 Move duration remains deliberate at 1080ms', () {
    final runtime = File(
      'lib/features/dula/presentation/aswang_animation_runtime.dart',
    ).readAsStringSync();

    expect(
      runtime,
      contains(
        'BeingAnimationContract(duration: Duration(milliseconds: 1080), frameCount: 5)',
      ),
    );
  });
}
