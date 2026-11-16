
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_hampas_presentation.dart';

void main() {
  test('M15.3-R9 Hampas uses six dedicated strong poses', () {
    final samples = <double>[.05, .20, .40, .55, .70, .90]
        .map((p) => sampleKapreHampasPresentation(p, facesRight: true).pose)
        .toList();

    expect(
      samples,
      <String>[
        'hampas_1',
        'hampas_2',
        'hampas_3',
        'hampas_4',
        'hampas_5',
        'hampas_6',
      ],
    );
  });

  test('M15.3-R9 Hampas keeps both owner directions mirrored', () {
    for (final p in <double>[.10, .25, .42, .58, .72, .92]) {
      final right = sampleKapreHampasPresentation(p, facesRight: true);
      final left = sampleKapreHampasPresentation(p, facesRight: false);

      expect(right.pose, left.pose);
      expect(right.x, closeTo(-left.x, .0001));
      expect(right.rotation, closeTo(-left.rotation, .0001));
      expect(right.y, closeTo(left.y, .0001));
      expect(right.scaleX, closeTo(left.scaleX, .0001));
      expect(right.scaleY, closeTo(left.scaleY, .0001));
    }
  });

  test('M15.3-R9 dedicated Hampas atlas exists in both directions', () {
    const root = 'assets/beings/kapre_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (var i = 1; i <= 6; i++) {
        final file = File('$root/kapre_${direction}_hampas_$i.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(50000), reason: file.path);
      }
    }
  });

  test('M15.3-R9 renderer uses stable Hampas pose key', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('kapreHampasPoseKey'));
    expect(source, contains('kapreHampasPresentation != null'));
    expect(source, contains('gaplessPlayback: true'));
  });

  test('M15.3-R9 protects Manananggal flicker contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
  });
}
