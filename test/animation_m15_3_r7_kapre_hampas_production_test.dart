import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_hampas_presentation.dart';

void main() {
  test('M15.3-R7 evolved contract accepts R9 strong Hampas sequence', () {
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

  test('M15.3-R7 evolved contract preserves Hampas renderer integration', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains("widget.attackId == 'kapre_heavy_strike'"));
    expect(source, contains('kapreHampasPresentation'));
    expect(source, contains('kapreHampasPoseKey'));
    expect(source, contains('gaplessPlayback: true'));
  });
}
