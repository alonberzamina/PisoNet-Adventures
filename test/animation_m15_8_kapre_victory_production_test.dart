
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_victory_presentation.dart';

void main() {
  test('M15.8 Victory progresses rise dominance flourish and settle', () {
    final a = sampleKapreVictoryPresentation(.10);
    final b = sampleKapreVictoryPresentation(.30);
    final c = sampleKapreVictoryPresentation(.58);
    final d = sampleKapreVictoryPresentation(.90);

    expect(a.pose, 'victory_1');
    expect(b.pose, 'victory_2');
    expect(c.pose, 'victory_3');
    expect(d.pose, 'victory_4');
    expect(c.auraOpacity, greaterThan(0));
  });

  test('M15.8 dedicated Victory atlas exists in both directions', () {
    const root = 'assets/beings/kapre_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (var i = 1; i <= 4; i++) {
        final file = File('$root/kapre_${direction}_victory_$i.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(50000), reason: file.path);
      }
    }
  });

  test('M15.8 renderer uses dedicated Victory presentation and precache', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreVictoryPresentation'));
    expect(source, contains('kapreVictoryEffectKey'));
    expect(source, contains('_precacheKapreVictoryFrames'));
    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.8 preserves Defeat Summon Hit Usok Hampas', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreDefeatPresentation'));
    expect(source, contains('kapreSummonPresentation'));
    expect(source, contains('kapreHitPresentation'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreHampasPresentation'));
    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
