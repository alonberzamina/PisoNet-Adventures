import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M54 Story Court routes basic Tiyanak attack through dedicated Kagat runtime', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('SuroyTiyanakSkillRuntime().useKagat'),
    );
    expect(
      source,
      contains('attacker.kind == SuroyPlayerBeingKind.tiyanak'),
    );
    expect(source, contains("TIYANAK - KAGAT:"));
    expect(source, contains("Key('m39_tae_throw')"));
    expect(source, contains("Key('m39_bakho')"));
  });
}
