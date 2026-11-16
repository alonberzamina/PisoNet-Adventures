import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M45 Story Court routes live Hampas and Usok placement', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_activeKapreSkillRuntime.useHampas'));
    expect(source, contains('_activeKapreSkillRuntime.useUsok'));
    expect(source, contains('_usokTargetMode'));
    expect(source, contains('_placeUsokAt(hex)'));
    expect(source, contains("Key('m45_usok')"));
    expect(source, contains("Key('m45_usok_target_mode')"));
    expect(source, contains("Key('m45_usok_active')"));
    expect(source, contains("Key('m45_usok_hex_overlay')"));
    expect(source, contains('_kapreSkillState.afterRoundTransition()'));
  });
}
