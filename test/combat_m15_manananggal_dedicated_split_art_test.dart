import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main() {
  test('Manananggal Upper and Lower bodies use dedicated transparent assets', () {
    const upper = 'assets/beings/manananggal_upper.png';
    const lower = 'assets/beings/manananggal_lower.png';

    expect(File(upper).existsSync(), isTrue);
    expect(File(lower).existsSync(), isTrue);
    expect(beingBattleAssetForBody('manananggal', 'upper'), upper);
    expect(beingBattleAssetForBody('manananggal', 'lower'), lower);
    expect(
      beingBattleAssetForBody('aswang', null),
      'assets/beings/aswang.png',
    );
  });

  test('temporary same-image split cropping is retired', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('beingBattleAssetForBody('));
    expect(source, contains('heightFactor:1'));
    expect(
      source,
      isNot(contains("heightFactor:widget.manananggalBodyPart==null?1:.56")),
    );
  });
}
