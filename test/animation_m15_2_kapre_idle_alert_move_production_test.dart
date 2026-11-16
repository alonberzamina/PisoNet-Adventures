
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M15.2 base Kapre states still route through production atlas', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreProductionBaseActive'));
    expect(source, contains('kapreFrameAsset'));
    expect(source, contains('kapreMovePoseKey'));
  });

  test('M15.2 evolved fallback uses directional production idle_1', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreFallbackFrameAsset'));
    expect(
      source,
      contains("kapre_\${kapreFrameDirection}_idle_1.png"),
    );
    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.2 evolved renderer preserves later dedicated Kapre states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHampasPresentation'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreHitPresentation'));
  });

  test('M15.2 evolved contract protects Manananggal flicker behavior', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
