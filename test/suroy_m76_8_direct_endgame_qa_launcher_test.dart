import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.8 exposes debug-only ephemeral Davao and Biringan QA entry points', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final approvedScreens = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    // The QA preset enum and preset values are owned by Suroy.
    expect(screen, contains('enum SuroyEndgameQaPreset'));
    expect(screen, contains('davaoOpening'));
    expect(screen, contains('davaoWave3'));
    expect(screen, contains('davaoTiyanakReveal'));
    expect(screen, contains('biringanOpening'));
    expect(screen, contains('biringanWave3'));
    expect(screen, contains('biringanManananggalReveal'));

    expect(screen, contains('final SuroyEndgameQaPreset? qaPreset'));
    expect(screen, contains('bool get isEphemeralQa => qaPreset != null'));
    expect(screen, contains('if (qaPreset != null)'));
    expect(screen, contains('_loadEndgameQaPreset(qaPreset)'));
    // Free battles share transient storage isolation without being QA presets.
    expect(screen, contains('qaLabel: widget.qaPreset != null'));
    expect(screen, isNot(contains('qaLabel: widget.isEphemeralQa')));
    expect(screen, contains('SUROY ENDGAME QA'));

    // approved_screens.dart owns only the debug entry point to the launcher.
    expect(
      approvedScreens,
      contains(
        "import '../../suroy/presentation/suroy_endgame_qa_launcher.dart';",
      ),
    );
    expect(
      approvedScreens,
      contains(
        "onPressed: () => openPage(context, const SuroyEndgameQaLauncher())",
      ),
    );
    expect(approvedScreens, contains("label: 'ENDGAME QA'"));
  });
}
