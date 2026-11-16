import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_bakunawa_battlefield_presentation.dart';

void main() {
  test('M25 partial emergence keeps Bakunawa discrete behind storm and coils', () {
    const state = SuroyBakunawaBattleState(
      phase: SuroyBakunawaBattlePhase.partialEmergence,
      round: 1,
      kaptanGuard: 3,
      gabaAnchorsCleared: 0,
      exposedRoundsSurvived: 0,
      onFinalInvocationHex: false,
      holyRainCasts: 0,
      activeWave: 1,
    );

    final p = SuroyBakunawaBattlefieldPresentation.fromBattle(state);
    expect(p.showSeaCoils, isTrue);
    expect(p.showHeadSilhouette, isTrue);
    expect(p.visualPhase, SuroyBakunawaVisualPhase.partialEmergence);
  });

  test('M25 final invocation exposes invocation glow', () {
    const state = SuroyBakunawaBattleState(
      phase: SuroyBakunawaBattlePhase.finalInvocation,
      round: 4,
      kaptanGuard: 2,
      gabaAnchorsCleared: 2,
      exposedRoundsSurvived: 2,
      onFinalInvocationHex: false,
      holyRainCasts: 1,
      activeWave: 3,
    );

    final p = SuroyBakunawaBattlefieldPresentation.fromBattle(state);
    expect(p.showInvocationGlow, isTrue);
    expect(p.visualPhase, SuroyBakunawaVisualPhase.finalInvocation);
  });
}
