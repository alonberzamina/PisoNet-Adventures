import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.6.4 Luring Song topology assertion uses isolated Dula rules', () {
    final source = File(
      'test/suroy_m53_luring_song_test.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        "import 'package:pisonet_adventures/features/suroy/pve/domain/"
        "suroy_pve_combat_runtime.dart';",
      ),
    );
    expect(source, contains('SuroyDulaPveCombatRules()'));
  });
}
