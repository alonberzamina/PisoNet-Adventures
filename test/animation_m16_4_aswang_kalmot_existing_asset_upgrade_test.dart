
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_kalmot_presentation.dart';

void main() {
  test('M16.4 evolved Kalmot uses supplemental and canonical pose contracts', () {
    final poses = <String>[
      for (final p in <double>[.08, .28, .52, .70, .92])
        sampleAswangKalmotPresentation(
          p,
          facesRight: true,
        ).pose,
    ];

    expect(
      poses,
      <String>[
        'windup',
        'existing_03',
        'impact',
        'existing_04',
        'existing_03',
      ],
    );
  });

  test('M16.4 evolved Kalmot mirrors pose identity on both owner directions', () {
    for (final p in <double>[.08, .28, .52, .70, .92]) {
      final right = sampleAswangKalmotPresentation(
        p,
        facesRight: true,
      );
      final left = sampleAswangKalmotPresentation(
        p,
        facesRight: false,
      );

      expect(right.pose, left.pose);
      expect(right.x, closeTo(-left.x, .0001));
      expect(right.rotation, closeTo(-left.rotation, .0001));
      expect(right.y, closeTo(left.y, .0001));
      expect(right.scaleX, closeTo(left.scaleX, .0001));
      expect(right.scaleY, closeTo(left.scaleY, .0001));
    }
  });

  test('M16.4 supplemental Kalmot PNGs exist', () {
    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>['windup', 'impact']) {
        final file = File(
          'assets/beings/aswang_kalmot_supplemental/'
          'aswang_${direction}_kalmot_$pose.png',
        );
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    }
  });

  test('M16.4 preserves canonical Kalmot atlas frames 03 and 04', () {
    for (final direction in <String>['right', 'left']) {
      for (final frame in <String>['03', '04']) {
        final file = File(
          'assets/beings/aswang_atlas/aswang_${direction}_$frame.png',
        );
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    }
  });

  test('M16.4 renderer routes pose contract and stable production key', () {
    final renderer = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      renderer,
      isNot(contains('aswangKalmotPresentation?.frameIndex')),
    );
    expect(renderer, contains('aswangKalmotPresentation?.pose'));
    expect(renderer, contains('aswangKalmotSupplementalAsset'));
    expect(renderer, contains('aswangProductionImageKey'));
    expect(renderer, contains('aswangBalatKayoImageKey'));
    expect(renderer, contains('gaplessPlayback:true'));
  });

  test('M16.4 preserves Kalmot runtime and impact timing', () {
    final runtime = File(
      'lib/features/dula/presentation/aswang_animation_runtime.dart',
    ).readAsStringSync();

    expect(runtime, contains('Duration(milliseconds: 820)'));
    expect(runtime, contains('impactProgress: .54'));
  });

  test('M16.4 preserves Tik-Tik later states and Balat-Kayo', () {
    final renderer = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(renderer, contains('AswangAnimationState.tikTik=>'));
    expect(renderer, contains('AswangAnimationState.hit=>7'));
    expect(renderer, contains('AswangAnimationState.defeat=>8'));
    expect(renderer, contains('AswangAnimationState.victory=>1'));
    expect(renderer, contains('widget.balatKayoActive'));
  });
}
