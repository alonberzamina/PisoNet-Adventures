import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

void main() {
  test('AF-M3.10 seals the complete Tiyanak Court animation inventory', () {
    expect(TiyanakAnimationState.values, <TiyanakAnimationState>[
      TiyanakAnimationState.idle,
      TiyanakAnimationState.summon,
      TiyanakAnimationState.alert,
      TiyanakAnimationState.moveNormal,
      TiyanakAnimationState.kagat,
      TiyanakAnimationState.taeThrow,
      TiyanakAnimationState.cry,
      TiyanakAnimationState.hitLight,
      TiyanakAnimationState.hitHeavy,
      TiyanakAnimationState.defeat,
      TiyanakAnimationState.victory,
    ]);
    expect(tiyanakAnimationContracts.keys.toSet(),
        TiyanakAnimationState.values.toSet());
    expect(
      tiyanakAnimationContracts.values.every(
        (contract) => contract.duration > Duration.zero &&
            contract.frameCount > 0,
      ),
      isTrue,
    );
  });

  test('AF-M3.10 locks approved physical-device attack timing and markers', () {
    final kagat = tiyanakAnimationContracts[TiyanakAnimationState.kagat]!;
    final tae = tiyanakAnimationContracts[TiyanakAnimationState.taeThrow]!;
    final bakho = tiyanakAnimationContracts[TiyanakAnimationState.cry]!;

    expect(tiyanakPhysicalDeviceTempo, 1.25);
    expect(kagat.duration, const Duration(milliseconds: 900));
    expect(kagat.impactProgress, .56);
    expect(tae.duration, const Duration(milliseconds: 1050));
    expect(tae.releaseProgress, .58);
    expect(bakho.duration, const Duration(milliseconds: 1800));
    expect(bakho.releaseProgress, .52);
  });

  test('AF-M3.10 keeps Reduce Motion finite and restrained for every state', () {
    for (final state in TiyanakAnimationState.values) {
      for (final facesRight in <bool>[true, false]) {
        final sample = sampleTiyanakMotion(
          state,
          .62,
          facesRight: facesRight,
          reduceMotion: true,
        );
        expect(sample.x.isFinite, isTrue, reason: '$state x');
        expect(sample.y.isFinite, isTrue, reason: '$state y');
        expect(sample.rotation.isFinite, isTrue, reason: '$state rotation');
        expect(sample.scaleX.isFinite, isTrue, reason: '$state scaleX');
        expect(sample.scaleY.isFinite, isTrue, reason: '$state scaleY');
        expect(sample.x.abs(), lessThanOrEqualTo(.03), reason: '$state x');
        expect(sample.rotation.abs(), lessThanOrEqualTo(.001),
            reason: '$state rotation');
      }
    }
  });

  test('AF-M3.10 seals directional art, VFX, and animation state priority', () {
    final art = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    for (final contract in <String>[
      "final tiyanakFrameDirection=_facesRight?'right':'left'",
      "'tiyanak_tae_\$tiyanakFrameDirection'",
      'tiyanakTaeProjectileEffectKey',
      'tiyanakBakhoEffectKey',
      'tiyanakSummonEffectKey',
      'tiyanakHitReactionEffectKey',
      'tiyanakDefeatEffectKey',
      'tiyanakVictoryEffectKey',
      'repeat(reverse: true)',
    ]) {
      expect(art, contains(contract), reason: contract);
    }

    final defeated = art.indexOf('final tiyanakState=widget.defeated');
    final victorious = art.indexOf(':isTiyanak && widget.victorious', defeated);
    final summon = art.indexOf(':isTiyanakSummon', victorious);
    final recoil = art.indexOf(':_recoilController.isAnimating', summon);
    final attack = art.indexOf(':isTiyanakKagat', recoil);
    final move = art.indexOf(':_moveController.isAnimating', attack);
    expect(<int>[defeated, victorious, summon, recoil, attack, move],
        everyElement(greaterThanOrEqualTo(0)));
    expect(defeated, lessThan(victorious));
    expect(victorious, lessThan(summon));
    expect(summon, lessThan(recoil));
    expect(recoil, lessThan(attack));
    expect(attack, lessThan(move));
  });

  test('AF-M3.10 seals authoritative shared Court victory wiring', () {
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court, contains('winnerPlayerId:_liveMatch?.winnerPlayerId'));
    expect(
      court,
      contains(
        'victorious:winnerPlayerId==being.ownerId &&\n'
        '                                  !being.isDefeated',
      ),
    );
  });
}
