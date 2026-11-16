import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Manananggal keeps stable image identity outside Move', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(source, contains('manananggalMovePoseKey'));
    expect(source, contains('gaplessPlayback:usesTiyanakFrames||isManananggal'));
  });

  test('semantic animation routing remains intact', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('manananggalDagitPoseName('));
    expect(source, contains('manananggalHagupitPoseName('));
    expect(source, contains('manananggalPagaspasPoseName('));
    expect(source, contains('manananggalHitPoseName('));
  });
}
