
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_defeat_presentation.dart';

void main() {
  test('M15.7 Defeat progresses stagger weaken collapse down fade', () {
    final a = sampleKapreDefeatPresentation(.10);
    final b = sampleKapreDefeatPresentation(.30);
    final c = sampleKapreDefeatPresentation(.56);
    final d = sampleKapreDefeatPresentation(.76);
    final e = sampleKapreDefeatPresentation(.94);

    expect(a.pose, 'defeat_1');
    expect(b.pose, 'defeat_2');
    expect(c.pose, 'defeat_3');
    expect(d.pose, 'defeat_4');
    expect(e.pose, 'defeat_4');
    expect(e.opacity, lessThan(1));
  });

  test('M15.7 dedicated Defeat atlas exists in both directions', () {
    const root = 'assets/beings/kapre_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (var i = 1; i <= 4; i++) {
        final file = File('$root/kapre_${direction}_defeat_$i.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(50000), reason: file.path);
      }
    }
  });

  test('M15.7 renderer uses dedicated Defeat presentation and precache', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreDefeatPresentation'));
    expect(source, contains('kapreDefeatEffectKey'));
    expect(source, contains('_precacheKapreDefeatFrames'));
    expect(source, contains('kapreDefeatOpacity'));
    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.7 Kapre bypasses generic defeat collapse and drift', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('isTiyanak||isManananggal||isKapre'));
    expect(
      source,
      contains('dy+((isTiyanak||isManananggal||isKapre)?0:'),
    );
  });

  test('M15.7 preserves Hit Summon Usok Hampas and flicker protection', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('_precacheKapreHitFrames'));
    expect(source, contains('_precacheKapreSummonFrames'));
    expect(source, contains('kapreHitPresentation'));
    expect(source, contains('kapreSummonPresentation'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreHampasPresentation'));
    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
