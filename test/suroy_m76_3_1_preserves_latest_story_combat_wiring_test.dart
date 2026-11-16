import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.3.1 exact-hex rebase preserves M54 and M55 Story combat wiring', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyTiyanakSkillRuntime().useKagat'));
    expect(source, contains('TIYANAK - KAGAT:'));
    expect(
      source,
      contains('SuroyCrossBeingInteractionRuntime().resolveFlashFloodReveal'),
    );
    expect(
      source,
      contains('SuroyCrossBeingInteractionRuntime().resolvePagaspasTerrain'),
    );
  });
}
