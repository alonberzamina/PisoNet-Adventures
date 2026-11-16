
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_summon_presentation.dart';

void main() {
  test('M15.6 Summon has gather rise manifestation and settle phases', () {
    final gather = sampleKapreSummonPresentation(.10);
    final rise = sampleKapreSummonPresentation(.34);
    final manifest = sampleKapreSummonPresentation(.58);
    final settle = sampleKapreSummonPresentation(.90);

    expect(gather.pose, 'summon_1');
    expect(rise.pose, 'summon_1');
    expect(manifest.pose, 'summon_2');
    expect(settle.pose, 'summon_3');

    expect(gather.reveal, lessThan(manifest.reveal));
    expect(settle.reveal, 1);
  });

  test('M15.6 dedicated Summon atlas exists in both directions', () {
    const root = 'assets/beings/kapre_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (var i = 1; i <= 3; i++) {
        final file = File('$root/kapre_${direction}_summon_$i.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(50000), reason: file.path);
      }
    }
  });

  test('M15.6 renderer uses dedicated Summon presentation and precache', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreSummonPresentation'));
    expect(source, contains('kapreSummonEffectKey'));
    expect(source, contains('_precacheKapreSummonFrames'));
    expect(source, contains('kapreSummonReveal'));
    expect(source, contains('kapreProductionImageKey'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.6 preserves Hit visibility repair and prior Kapre states', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('_precacheKapreHitFrames'));
    expect(source, contains('kapreFallbackFrameAsset'));
    expect(source, contains('kapreHitPresentation'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreHampasPresentation'));
  });

  test('M15.6 protects Manananggal flicker contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
