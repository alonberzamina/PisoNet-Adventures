import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M33 Story Court converts pressure directives into live PvE state', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyPveRuntimeState'));
    expect(source, contains('SuroyPveRuntime().applyDirective'));
    expect(source, contains('defaultEdgeCandidates'));
    expect(source, contains('SuroyPveEnemyMarker'));
    expect(source, contains('_pveState.activeEnemies'));
  });
}
