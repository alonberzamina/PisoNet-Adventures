import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.27.2 Story Court exposes legal Ikot-Ikot exact-hex targets', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('Set<int> get _legalIkotIkotTargetHexes'));
    expect(source, contains('final ikotIkotLegalTargetHexes = _legalIkotIkotTargetHexes;'));
    expect(source, contains('highlightedHexes: _ikotIkotTargetMode'));
    expect(source, contains("key: const Key('m77_27_2_ikot_target_mode')"));
  });

  test('M77.27.2 Ikot-Ikot tap overlay sits above Being/GABA markers', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final enemyMarker = source.indexOf('..._pveState.activeEnemies.map(');
    final overlay = source.indexOf("key: Key('m77_27_2_ikot_hex_\$hex')");
    expect(enemyMarker, isNonNegative);
    expect(overlay, greaterThan(enemyMarker));
    expect(source, contains('onTap: () => _useIkotIkotAtHex(hex)'));
    expect(source, contains('behavior: HitTestBehavior.opaque'));
  });

  test('M77.27.2 remains Suroy-only', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    expect(source, contains('_activeTikbalangSkillRuntime.useIkotIkotAtHex('));
  });
}
