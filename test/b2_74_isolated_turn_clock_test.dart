import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_turn_timer_rules.dart';

void main(){
  test('rounds 1 through 19 receive three minutes',(){
    expect(DulaTurnTimerRules.durationForRound(1),180);
    expect(DulaTurnTimerRules.durationForRound(19),180);
  });

  test('round 20 onward receives ninety seconds',(){
    expect(DulaTurnTimerRules.durationForRound(20),90);
    expect(DulaTurnTimerRules.durationForRound(21),90);
    expect(DulaTurnTimerRules.durationForRound(999),90);
  });

  test('restored time cannot exceed the current round allocation',(){
    expect(DulaTurnTimerRules.normalizeRestoredSeconds(round:19,seconds:173),173);
    expect(DulaTurnTimerRules.normalizeRestoredSeconds(round:20,seconds:173),90);
    expect(DulaTurnTimerRules.normalizeRestoredSeconds(round:20,seconds:44),44);
  });

  test('Court uses isolated generation-guarded timers for every handoff',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final timer=source.split('void _startLiveTurnTimer').last
        .split('@override\n  void didChangeAppLifecycleState').first;
    expect(source.contains('final generation=++_liveTimerGeneration'),isTrue);
    expect(source.contains('generation!=_liveTimerGeneration'),isTrue);
    expect(source.contains('final playerId=match.currentPlayerId'),isTrue);
    expect(source.contains('liveMatch.currentPlayerId!=playerId'),isTrue);
    expect(timer.contains('_cancelLiveTurnTimer();'),isTrue);
    expect(timer.contains('if(_isNetworkCourt){'),isTrue);
    expect(timer.contains(
      'networkSession?.submitAuthoritativeTurnTimeout();',
    ),isTrue,reason:'the host must submit the synchronized timeout PASS');
    expect(timer.contains('final result=liveMatch.passAction();'),isTrue);
    expect(timer.contains(
      'if(result.ok)_runTurnTransition(previousPlayer,previousRound);',
    ),isTrue,reason:'local and AI timeout must retain the guarded handoff');
  });

  test('manual pass timeout transition and resume use one clock policy',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('DulaTurnTimerRules.normalizeRestoredSeconds('),isTrue);
    expect(source.contains('_startLiveTurnTimer(preserveSeconds:true);'),isTrue);
    expect(source.contains('_liveSeconds=DulaTurnTimerRules.durationForRound(match.round);'),isTrue);
    expect(source.contains('transitionGeneration!=_turnTransitionGeneration'),isTrue);
  });
}
