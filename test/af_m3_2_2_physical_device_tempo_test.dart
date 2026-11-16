import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';
import 'package:pisonet_adventures/features/home/presentation/play_screen.dart';

void main(){
  test('AF-M3.2.2 applies 1.25x tempo only to active Tiyanak motion',(){
    expect(tiyanakPhysicalDeviceTempo,1.25);
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.idle]!.duration,
      const Duration(milliseconds:3200),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.summon]!.duration,
      const Duration(milliseconds:2000),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.alert]!.duration,
      const Duration(milliseconds:650),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.moveNormal]!.duration,
      const Duration(milliseconds:875),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.kagat]!.duration,
      const Duration(milliseconds:900),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.taeThrow]!.duration,
      const Duration(milliseconds:1050),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.cry]!.duration,
      const Duration(milliseconds:1800),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.hitLight]!.duration,
      const Duration(milliseconds:400),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.hitHeavy]!.duration,
      const Duration(milliseconds:650),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.defeat]!.duration,
      const Duration(milliseconds:1400),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.victory]!.duration,
      const Duration(milliseconds:1800),
    );
  });

  test('impact and release remain normalized and synchronized',(){
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.kagat]!.impactProgress,
      .56,
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.taeThrow]!.releaseProgress,
      .58,
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.cry]!.releaseProgress,
      .52,
    );
  });

  test('Battle Tray coin flip uses independent physical-device tempo',(){
    expect(battleTrayCoinFlipTempo,2.0);
    expect(battleTrayCoinFlipDuration,const Duration(milliseconds:3000));
    const curve=BattleTrayCoinFlipCurve();
    expect(curve.transform(.10),0);
    expect(curve.transform(.90),1);
    // The result hold is deliberately longer than the anticipation hold, so
    // elapsed midpoint is slightly beyond rotational midpoint.
    expect(curve.transform(.50),closeTo(.5440667617,.0001));
  });
}
