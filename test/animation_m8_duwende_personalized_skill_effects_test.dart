import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/duwende_animation_runtime.dart';

void main() {
  test('Duwende personalized skills have distinct live effect identities', () {
    expect(duwendePitikBatoEffectKey.toString(), contains('pitik_bato'));
    expect(duwendePunsoEffectKey.toString(), contains('punso'));
    expect(duwendeTabiTabiEffectKey.toString(), contains('tabi_tabi'));
  });

  test('Court renderer wires all three effects to their skill states', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(art, contains('_DuwendePitikBatoPainter'));
    expect(art, contains('_DuwendePunsoPainter'));
    expect(art, contains('_DuwendeTabiTabiPainter'));
    expect(art, contains('duwendePitikBatoEffectKey'));
    expect(art, contains('duwendePunsoEffectKey'));
    expect(art, contains('duwendeTabiTabiEffectKey'));
  });

  test('visual releases retain the M6 authoritative timing', () {
    expect(
      duwendeAnimationContracts[DuwendeAnimationState.pitikBato]!
          .releaseProgress,
      .48,
    );
    expect(
      duwendeAnimationContracts[DuwendeAnimationState.punso]!.releaseProgress,
      .56,
    );
    expect(
      duwendeAnimationContracts[DuwendeAnimationState.tabiTabiPo]!
          .releaseProgress,
      .62,
    );
  });
}
