import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_usok_presentation.dart';

void main() {
  test('M15.4-R3 Usok has dedicated charge burst and settle poses', () {
    final draw = sampleKapreUsokPresentation(.16, facesRight: true);
    final charge = sampleKapreUsokPresentation(.36, facesRight: true);
    final burst = sampleKapreUsokPresentation(.58, facesRight: true);
    final settle = sampleKapreUsokPresentation(.90, facesRight: true);

    expect(draw.pose, 'usok_1');
    expect(charge.pose, 'usok_2');
    expect(burst.burstProgress, greaterThan(0));
    expect(settle.pose, 'usok_3');
  });

  test('M15.4-R3 renderer avoids nullable Usok transform routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreUsokPresentation'));
    expect(source, contains('kapreUsokPoseKey'));
    expect(source, contains('kapreUsokEffectKey'));
    expect(source, contains('_KapreUsokPainter'));

    expect(source, isNot(contains('kapreUsokPresentation.x')));
    expect(source, isNot(contains('kapreUsokPresentation.y')));
    expect(source, isNot(contains('kapreUsokPresentation.rotation')));
    expect(source, isNot(contains('kapreUsokPresentation.scaleX')));
    expect(source, isNot(contains('kapreUsokPresentation.scaleY')));
  });

  test('M15.4-R3 preserves approved Hampas flicker repair', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHampasPresentation'));
    expect(source, contains('kapreHampasPoseKey'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.4-R3 protects Manananggal flicker contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
