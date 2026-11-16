
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_animation_runtime.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_base_presentation.dart';

void main() {
  test('M16.3 existing-asset Idle still uses canonical 00 and 01', () {
    final frames = <int>{
      for (final p in <double>[.05, .25, .55, .62, .72, .92])
        sampleAswangBasePresentation(
          AswangAnimationState.idle,
          p,
          facesRight: true,
        ).frameIndex,
    };

    expect(frames, containsAll(<int>[0, 1]));
    expect(frames.every((f) => f == 0 || f == 1), isTrue);
  });

  test('M16.3 existing-asset Alert remains canonical frame 01', () {
    for (final p in <double>[.1, .5, .9]) {
      expect(
        sampleAswangBasePresentation(
          AswangAnimationState.alert,
          p,
          facesRight: true,
        ).frameIndex,
        1,
      );
    }
  });

  test('M16.3 evolved Move uses canonical five-beat sequence', () {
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

  test('M16.3 evolved Move duration is 1080ms while attacks remain locked', () {
    final runtime = File(
      'lib/features/dula/presentation/aswang_animation_runtime.dart',
    ).readAsStringSync();

    expect(
      runtime,
      contains(
        'AswangAnimationState.move:\n'
        '      BeingAnimationContract(duration: Duration(milliseconds: 1080), frameCount: 5)',
      ),
    );

    expect(runtime, contains('Duration(milliseconds: 820)'));
    expect(runtime, contains('impactProgress: .54'));
    expect(runtime, contains('Duration(milliseconds: 1040)'));
    expect(runtime, contains('releaseProgress: .34'));
    expect(runtime, contains('impactProgress: .72'));
  });

  test('M16.3 still uses no replacement Aswang production atlas', () {
    expect(
      Directory('assets/beings/aswang_production_atlas').existsSync(),
      isFalse,
    );

    final renderer = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      renderer,
      isNot(contains('assets/beings/aswang_production_atlas/')),
    );
  });

  test('M16.3 preserves later-state mappings and Balat-Kayo', () {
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
}
