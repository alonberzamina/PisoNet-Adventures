
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16.4-R1 uses pose contract and not obsolete frameIndex getter', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('aswangKalmotPresentation?.frameIndex')),
    );
    expect(
      source,
      contains("aswangKalmotPresentation?.pose=='existing_04'?4:3"),
    );
  });

  test('M16.4-R1 declares frame direction before supplemental asset use', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    final direction = source.indexOf('final aswangFrameDirection=');
    final supplemental = source.indexOf('final aswangKalmotSupplementalAsset=');

    expect(direction, greaterThanOrEqualTo(0));
    expect(supplemental, greaterThan(direction));
  });

  test('M16.4-R1 approved supplemental assets exist', () {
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

  test('M16.4-R1 preserves stable Aswang renderer keys', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('aswangProductionImageKey'));
    expect(source, contains('aswangBalatKayoImageKey'));
    expect(source, contains('gaplessPlayback:true'));
  });

  test('M16.4-R1 keeps M16.3 Move activation repair', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('movePresentationActive'));
  });
}
