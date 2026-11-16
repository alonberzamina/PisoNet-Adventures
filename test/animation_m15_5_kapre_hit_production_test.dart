
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_hit_presentation.dart';

void main() {
  test('M15.5 Kapre Hit has impact recoil and recovery poses', () {
    final impact = sampleKapreHitPresentation(.08);
    final recoil = sampleKapreHitPresentation(.36);
    final recover = sampleKapreHitPresentation(.78);

    expect(impact.pose, 'hit_1');
    expect(recoil.pose, 'hit_2');
    expect(recover.pose, 'hit_3');
    expect(impact.flashOpacity, greaterThan(0));
    expect(recover.flashOpacity, 0);
  });

  test('M15.5 dedicated Hit atlas exists in both directions', () {
    const root = 'assets/beings/kapre_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (var i = 1; i <= 3; i++) {
        final file = File('$root/kapre_${direction}_hit_$i.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(50000), reason: file.path);
      }
    }
  });

  test('M15.5 renderer uses stable Hit pose and impact effect', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHitPresentation'));
    expect(source, contains('kapreHitPoseKey'));
    expect(source, contains('kapreHitEffectKey'));
    expect(source, contains('_KapreHitPainter'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.5 preserves Hampas and Usok integrations', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHampasPresentation'));
    expect(source, contains('kapreHampasPoseKey'));
    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreUsokPoseKey'));
  });

  test('M15.5 protects Manananggal flicker contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
