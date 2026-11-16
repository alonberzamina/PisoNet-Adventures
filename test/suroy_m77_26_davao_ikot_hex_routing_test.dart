import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.26 Davao routes Ikot-Ikot as a hex-targeted AOE', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('Future<void> _useIkotIkotAtHex(int targetHex)'));
    expect(source, contains('_activeTikbalangSkillRuntime.useIkotIkotAtHex('));
    expect(source, contains("case 'tikbalang_lost_trail':"));
    expect(source, contains("Choose a hex for IKOT-IKOT."));
    expect(source, contains('_useIkotIkotAtHex(targetHex);'));
    expect(
      source,
      isNot(contains("Select a GABA Being target first.\\n      return;\\n    }\\n\\n    final result = _activeTikbalangSkillRuntime.useIkotIkot(")),
    );
  });
}
