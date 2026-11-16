import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.8 pan/court coordinate alignment remains unchanged', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('final sceneWidth = viewport.width * 1.20;'));
    expect(screen, contains('final sceneSize = Size(sceneWidth, viewport.height);'));
    expect(screen, contains('final layout = SuroyCourt3x10Foundation.fit(sceneSize);'));
    expect(screen, contains('final x = -travel * (1 - panProgress.clamp(0.0, 1.0));'));
    expect(screen, contains("key: const Key('m77_10_scene1_actual_siquijor_map')"));
    expect(screen, contains("key: const Key('m77_10_scene1_boy_display_hex12')"));
    expect(
      screen,
      contains("Key('m77_10_scene1_being_\${being.beingId}_\${being.hex}')"),
    );
  });
}
