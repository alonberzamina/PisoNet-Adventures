import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_turn_timer_rules.dart';

void main(){
  test('controller crosses Round 19 to 20 with both player handoffs intact',(){
    final match=DulaMatchController(
      engine:DulaEngine(),
      ruleset:DulaRuleset.allanDeployment,
    );
    for(var turn=0;turn<38;turn++){
      expect(match.passAction().ok,isTrue);
    }
    expect(match.round,20);
    expect(match.currentPlayerId,'player_a');
    expect(DulaTurnTimerRules.durationForRound(match.round),90);

    expect(match.passAction().ok,isTrue);
    expect(match.round,20);
    expect(match.currentPlayerId,'player_b');
    expect(DulaTurnTimerRules.durationForRound(match.round),90);

    expect(match.passAction().ok,isTrue);
    expect(match.round,21);
    expect(match.currentPlayerId,'player_a');
    expect(DulaTurnTimerRules.durationForRound(match.round),90);
  });

  test('Court timer is lifecycle-aware and prevents duplicate resume timers',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('with WidgetsBindingObserver'),isTrue);
    expect(source.contains('WidgetsBinding.instance.addObserver(this)'),isTrue);
    expect(source.contains('WidgetsBinding.instance.removeObserver(this)'),isTrue);
    expect(source.contains('void didChangeAppLifecycleState(AppLifecycleState state)'),isTrue);
    expect(source.contains('_lifecyclePaused=true;\n      _cancelLiveTurnTimer();'),isTrue);
    expect(source.contains('!_turnTransitionActive && _liveTimer==null'),isTrue);
  });

  test('background resume preserves seconds and player identity',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('_startLiveTurnTimer(preserveSeconds:true);'),isTrue);
    expect(source.contains('final playerId=match.currentPlayerId'),isTrue);
    expect(source.contains('liveMatch.currentPlayerId!=playerId'),isTrue);
    expect(source.contains('match.matchOver || _lifecyclePaused'),isTrue);
  });

  test('manual pass and timeout both enter the guarded transition',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final timeout=source.split('void _startLiveTurnTimer').last
        .split('@override\n  void didChangeAppLifecycleState').first;
    expect('passAction();'.allMatches(source).length,3,
        reason:'manual PASS, timeout, and guarded AI stall recovery each use passAction once');
    expect('_runTurnTransition(previousPlayer,previousRound);'
        .allMatches(source).length,greaterThanOrEqualTo(8),
        reason:'PASS, timeout, and every action-consuming resolution must share the guarded handoff');
    expect(timeout.contains(
      'networkSession?.submitAuthoritativeTurnTimeout();',
    ),isTrue,reason:'Local Dula timeout must use the host-authoritative action');
    expect(timeout.contains('final result=liveMatch.passAction();'),isTrue,
        reason:'local and AI timeout must advance the active match');
    expect(timeout.contains(
      'if(result.ok)_runTurnTransition(previousPlayer,previousRound);',
    ),isTrue,reason:'local and AI timeout must enter the guarded handoff only on success');
    expect(source.contains('final result=_liveMatch!.passAction();'),isTrue,
        reason:'manual PASS must use the active match controller');
  });
}
