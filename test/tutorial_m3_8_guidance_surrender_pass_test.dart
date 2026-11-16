import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final screen=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();
  final match=File(
    'lib/features/dula/domain/dula_match_controller.dart',
  ).readAsStringSync();

  test('Tutorial M3.8 calmly guides Snare Coin then exact DEPLOY action',(){
    expect(screen,contains('duration:const Duration(milliseconds:3000)'));
    expect(screen,contains("final actionTarget=(_tutorialStep==1 || _tutorialStep==5) && _coinActionRingOpen"));
    expect(screen,contains('final snareTarget=_tutorialStep==5 && _trapDeployId==null && !_coinActionRingOpen'));
    expect(screen,contains("_coinActionRingOpen?'The Snare is ready. Tap DEPLOY.':'Hold Snare Wire.'"));
    expect(screen,contains("_coinActionRingOpen?'TAP: DEPLOY':'HOLD: Snare Wire'"));
    expect(screen,contains('tutorialPrimaryActionLink:widget.tutorialMode && (_tutorialStep==1 || _tutorialStep==5)?_tutorialPrimaryActionLink:null'));
  });

  test('M3.8 adds protected surrender above turn orbs',(){
    expect(screen,contains("message:'Hold Turn orbs to surrender'"));
    expect(screen,contains('onSurrender:_requestSurrender'));
    expect(screen,contains("widget.tutorialMode?'LEAVE HOW TO PLAY?':'SURRENDER DULA?'"));
    expect(screen,contains('final result=_liveMatch?.surrenderCurrentPlayer()'));
    expect(match,contains('M3ActionResult surrenderCurrentPlayer()'));
    expect(match,contains("winnerPlayerId = surrenderingPlayerId == 'player_a' ? 'player_b' : 'player_a'"));
  });

  test('M3.8 enlarges PASS and preserves responsive clearance',(){
    expect(screen,contains('final passWidth=75*chromeScale'));
    expect(screen,contains('height:34*chromeScale'));
    expect(screen,contains('minimumSize:Size(passWidth,34*chromeScale)'));
    expect(screen,contains('fontSize:11*chromeScale'));
    expect(screen,contains('right:5*chromeScale+passWidth+arrowWidth+8*chromeScale+passClearance'));
  });
}
