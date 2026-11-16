
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M15.2-R4 summon remains clean and now uses dedicated production frames', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreCleanSummonFrameActive'));
    expect(source, contains('kapreSummonPresentation'));
    expect(source, contains("kapreSummonPresentation?.pose ?? 'summon_1'"));
    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('kapreFallbackFrameAsset'));
  });

  test('M15.2-R4 evolved contract preserves later dedicated Kapre states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHampasPresentation'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreHitPresentation'));
    expect(source, contains('gaplessPlayback: true'));
  });
}
