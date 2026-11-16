import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.6.1 parity imports resolve from suroy/pve/domain depth', () {
    final rules = File(
      'lib/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart',
    ).readAsStringSync();

    expect(
      rules,
      contains("import '../../../../core/models/being_attack.dart';"),
    );
    expect(
      rules,
      contains("import '../../../../data/prototype_combat_profiles.dart';"),
    );
    expect(
      rules,
      isNot(contains("import '../../../core/models/being_attack.dart';")),
    );
    expect(
      rules,
      isNot(
        contains("import '../../../data/prototype_combat_profiles.dart';"),
      ),
    );
  });

  test('M76.16.6.1 removes superseded movement-service import', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      screen,
      isNot(contains("suroy_player_being_movement.dart")),
    );
    expect(screen, contains("suroy_dula_gameplay_parity.dart"));
  });
}
