import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12.3.3 cumulative Manananggal routing uses production semantic helpers', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('manananggal_production_atlas'));
    expect(source, contains('manananggalDagitPoseName('));
    expect(source, contains('manananggalHagupitPoseName('));
    expect(source, contains('manananggalPagaspasPoseName('));
  });
}
