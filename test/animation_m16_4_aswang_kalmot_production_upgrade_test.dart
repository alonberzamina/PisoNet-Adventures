
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_kalmot_presentation.dart';

void main() {
  test('M16.4 Kalmot sequence includes supplemental and canonical poses', () {
    final poses = <String>[
      for (final p in <double>[.08, .28, .52, .70, .92])
        sampleAswangKalmotPresentation(
          p,
          facesRight: true,
        ).pose,
    ];

    expect(poses, <String>[
      'windup',
      'existing_03',
      'impact',
      'existing_04',
      'existing_03',
    ]);
  });

  test('M16.4 approved supplemental PNGs exist in both directions', () {
    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>['windup', 'impact']) {
        final file = File(
          'assets/beings/aswang_kalmot_supplemental/'
          'aswang_${direction}_kalmot_$pose.png',
        );
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(1000), reason: file.path);
      }
    }
  });

  test('M16.4 preserves canonical atlas files', () {
    for (final direction in <String>['right', 'left']) {
      for (final frame in <int>[3, 4]) {
        final file = File(
          'assets/beings/aswang_atlas/'
          'aswang_${direction}_${frame.toString().padLeft(2, '0')}.png',
        );
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    }
  });

  test('M16.4 renderer routes supplemental Kalmot assets with stable key', () {
    final renderer = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(renderer, contains('aswangKalmotSupplementalAsset'));
    expect(
      renderer,
      contains('assets/beings/aswang_kalmot_supplemental/'),
    );
    expect(renderer, contains('aswangProductionImageKey'));
    expect(renderer, contains('aswangBalatKayoImageKey'));
    expect(renderer, contains('gaplessPlayback:true'));
  });

  test('M16.4 Kalmot still mirrors motion by owner', () {
    for (final p in <double>[.10, .30, .52, .72, .90]) {
      final right = sampleAswangKalmotPresentation(p, facesRight: true);
      final left = sampleAswangKalmotPresentation(p, facesRight: false);

      expect(right.pose, left.pose);
      expect(right.x, closeTo(-left.x, .0001));
      expect(right.rotation, closeTo(-left.rotation, .0001));
      expect(right.y, closeTo(left.y, .0001));
    }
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

  test('M16.4 does not restore rejected general Aswang production atlas', () {
    final renderer = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      renderer,
      isNot(contains('assets/beings/aswang_production_atlas/')),
    );
  });
}
