import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.15.2 Dula guard no longer protects Suroy files', () {
    final manifest = File(
      'tools/dula_protection/DULA_BASELINE_SHA256.tsv',
    ).readAsLinesSync();

    final protectedPaths = manifest
        .skip(1)
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.split('\t').last)
        .toList(growable: false);

    expect(
      protectedPaths.where((path) => path.startsWith('test/suroy')),
      isEmpty,
    );
    expect(
      protectedPaths.where((path) => path.startsWith('lib/features/dula/')),
      isNotEmpty,
    );
  });

  test('M76.15.2 legacy contracts require independent Suroy court code', () {
    final m8 = File('test/suroy_endgame_m8_dula_isolation_test.dart')
        .readAsStringSync();
    final m9 = File('test/suroy_endgame_m9_court15_contract_test.dart')
        .readAsStringSync();
    final m19 = File('test/suroy_m19_dula_isolation_test.dart')
        .readAsStringSync();

    for (final source in <String>[m8, m9, m19]) {
      expect(source.contains("import '../../dula/"), isFalse);
      expect(source.contains('approved exception'), isFalse);
    }

    expect(m8, contains('fully Suroy-owned'));
    expect(m9, contains('Suroy-owned exact-hex'));
    expect(m19, contains('fully Suroy-owned'));
  });
}
