import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M52 Story Court wires all three Duwende skills and shield damage interception', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyDuwendeSkillState _duwendeSkillState'));
    expect(source, contains('_activeDuwendeSkillRuntime.usePitikBato'));
    expect(source, contains('_activeDuwendeSkillRuntime.usePunso'));
    expect(source, contains('_activeDuwendeSkillRuntime.useTabiTabiPo'));
    expect(source, contains('absorbDamage('));
    expect(source, contains("Key('m52_punso')"));
    expect(source, contains("Key('m52_tabi_tabi_po')"));
  });
}
