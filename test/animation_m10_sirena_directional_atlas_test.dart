import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/sirena_animation_runtime.dart';

void main() {
  test('Sirena directional atlas contains every approved state frame', () {
    for (final direction in <String>['right', 'left']) {
      for (var index = 0; index < 9; index++) {
        final id = index.toString().padLeft(2, '0');
        expect(
          File('assets/beings/sirena_atlas/sirena_${direction}_$id.png')
              .existsSync(),
          isTrue,
          reason: '$direction frame $id',
        );
      }
    }
  });

  test('Sirena live Court wiring covers all approved skills', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(art, contains("widget.attackId=='sirena_claw'"));
    expect(art, contains("widget.attackId=='sirena_water_lash'"));
    expect(art, contains("widget.attackId=='sirena_luring_song'"));
    expect(art, contains('sirenaFrameAsset'));
    expect(art, contains('sampleSirenaMotion'));
    expect(
      sirenaAnimationContracts.keys.toSet(),
      SirenaAnimationState.values.toSet(),
    );
  });

  test('pubspec registers the Sirena atlas directory', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/beings/sirena_atlas/'));
  });
}
