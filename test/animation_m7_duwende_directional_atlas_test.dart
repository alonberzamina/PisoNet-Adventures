import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/duwende_animation_runtime.dart';

void main() {
  test('Duwende directional atlas contains every approved state frame', () {
    for (final direction in <String>['right', 'left']) {
      for (var index = 0; index < 9; index++) {
        final id = index.toString().padLeft(2, '0');
        expect(
          File('assets/beings/duwende_atlas/duwende_${direction}_$id.png')
              .existsSync(),
          isTrue,
          reason: '$direction frame $id',
        );
      }
    }
  });

  test('Duwende live Court wiring covers every personalized skill', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(art, contains("widget.attackId=='duwende_stone_toss'"));
    expect(art, contains("widget.attackId=='duwende_earth_ripple'"));
    expect(art, contains("widget.attackId=='duwende_tabi_tabi_po'"));
    expect(art, contains('duwendeFrameAsset'));
    expect(art, contains('sampleDuwendeMotion'));
    expect(
      duwendeAnimationContracts.keys.toSet(),
      DuwendeAnimationState.values.toSet(),
    );
  });

  test('pubspec registers the Duwende atlas directory', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/beings/duwende_atlas/'));
  });
}
