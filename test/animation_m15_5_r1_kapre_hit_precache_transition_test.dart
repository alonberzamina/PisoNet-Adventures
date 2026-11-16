
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M15.5-R1 precaches directional Kapre Hit frames', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('_kapreHitFramesPrecached'));
    expect(source, contains('void _precacheKapreHitFrames()'));
    expect(source, contains('_precacheKapreHitFrames();'));
    expect(source, contains('precacheImage('));
    expect(source, contains("kapre_\${frameDirection}_hit_\$i.png"));
  });

  test('M15.5-R1 keeps one stable image state across all Kapre production frames', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('key: kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.5-R1 uses clean production idle fallback', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreFallbackFrameAsset'));
    expect(source, contains("kapre_\${kapreFrameDirection}_idle_1.png"));
  });

  test('M15.5-R1 preserves dedicated Hit and prior Kapre states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHitPresentation'));
    expect(source, contains('kapreHitPoseKey'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreUsokPoseKey'));
    expect(source, contains('kapreHampasPresentation'));
    expect(source, contains('kapreHampasPoseKey'));
  });

  test('M15.5-R1 protects Manananggal flicker contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
