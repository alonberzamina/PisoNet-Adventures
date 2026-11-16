import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.8.1 QA launcher resolves shared ornate frame and pressure trigger types', () {
    final launcher = File(
      'lib/features/suroy/presentation/suroy_endgame_qa_launcher.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      launcher,
      contains("import '../../../app/pisonet_ui_architecture.dart';"),
    );
    expect(launcher, contains('OrnateFrame('));
    expect(
      screen,
      contains("import '../objectives/domain/suroy_objective_pressure.dart';"),
    );
    expect(
      screen,
      contains('SuroyObjectivePressureTrigger.onHoldProgress'),
    );
  });

  test('M76.8.1 preserves normal Story gateway and debug prototype contract', () {
    final home = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final legacyContract = File(
      'test/suroy_endgame_m15_persistence_screen_contract_test.dart',
    ).readAsStringSync();

    expect(home, contains('openSuroyStoryMode(context'));
    expect(home, contains('if (kDebugMode)'));
    expect(home, contains("label: 'ENDGAME PROTOTYPE'"));
    expect(legacyContract, contains("home.contains('if (kDebugMode)')"));
    expect(legacyContract, contains("home.contains(\"label: 'ENDGAME PROTOTYPE'\")"));
  });
}
