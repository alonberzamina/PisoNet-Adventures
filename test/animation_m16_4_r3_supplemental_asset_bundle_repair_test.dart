
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('M16.4-R3 pubspec declares supplemental Kalmot asset folder', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      pubspec,
      contains('assets/beings/aswang_kalmot_supplemental/'),
    );
  });

  test('M16.4-R3 all four supplemental PNG files exist', () {
    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>['windup', 'impact']) {
        final path =
            'assets/beings/aswang_kalmot_supplemental/'
            'aswang_${direction}_kalmot_$pose.png';
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('M16.4-R3 all four supplemental PNGs resolve through rootBundle', () async {
    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>['windup', 'impact']) {
        final path =
            'assets/beings/aswang_kalmot_supplemental/'
            'aswang_${direction}_kalmot_$pose.png';

        final data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(1000), reason: path);
      }
    }
  });

  test('M16.4-R3 preserves Kalmot renderer route', () {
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
  });

  test('M16.4-R3 preserves M16.4 runtime timing', () {
    final runtime = File(
      'lib/features/dula/presentation/aswang_animation_runtime.dart',
    ).readAsStringSync();

    expect(runtime, contains('Duration(milliseconds: 820)'));
    expect(runtime, contains('impactProgress: .54'));
  });
}
