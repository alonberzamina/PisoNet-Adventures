import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.7 ocean and wind opening survives continuous Scene 1 to Scene 2 flow', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains("import 'package:audioplayers/audioplayers.dart';"));
    expect(screen, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(screen, contains('sceneBeings: sceneBeings,'));
    expect(screen, contains('class _Chapter16Scene1CourtPrelude extends StatelessWidget'));
    expect(screen, contains("key: const Key('m77_10_scene1_ocean_to_party_pan')"));
    expect(screen, contains("AssetSource('audio/sfx/water.wav')"));
    expect(screen, contains("AssetSource('audio/sfx/wind_soft.wav')"));
    expect(screen, contains("key: const Key('m77_10_scene1_boy_display_hex12')"));
    expect(screen, contains('final sceneWidth = viewport.width * 1.20;'));
    expect(screen, contains('final travel = sceneWidth - viewport.width;'));
    expect(screen, contains('final x = -travel * (1 - panProgress.clamp(0.0, 1.0));'));
    expect(
      screen,
      contains(
        "'The sea had been restless since morning. By afternoon, even the spirits had grown quiet.'",
      ),
    );

    expect(screen, contains("key: Key('m77_19_scene_bridge_\$beat')"));
    expect(screen, isNot(contains("'BEGIN SCENE 2'")));
  });
}
