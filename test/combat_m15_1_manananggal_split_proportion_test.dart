import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main() {
  test('stationary Lower Body uses calibrated Court scale', () {
    expect(manananggalLowerBodyCourtScale, closeTo(.62, .0001));

    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(
      source,
      contains("scale:widget.manananggalBodyPart=='lower'"),
    );
    expect(source, contains('?manananggalLowerBodyCourtScale'));
    expect(source, contains('alignment:Alignment.bottomCenter'));
  });

  test('Upper Body remains at full shared figure scale', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('?manananggalLowerBodyCourtScale\n                                      :1'),
    );
  });
}
