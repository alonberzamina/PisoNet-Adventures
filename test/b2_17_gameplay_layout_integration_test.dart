import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final file=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  );

  test('development heading remains removed',(){
    final source=file.readAsStringSync();
    expect(source.contains('COMPACT HUD TEST FIX'),isFalse);
    expect(source.contains('VILLAGE → FOREST → CLEARING → COAST → WATER'),isFalse);
  });

  test('normal hex taps select without consuming actions',(){
    final source=file.readAsStringSync();
    expect(source.contains('if(_paused)return;'),isTrue);
    expect(source.contains('if(_summonBeingId==null){'),isTrue);
    expect(source.contains('setState(()=>selectedHex=globalHex);'),isTrue);
    expect(source.contains('_actions-=1;'),isFalse);
    expect(source.contains('_hitGlobalHex('),isTrue);
  });

  test('summon placement uses legal Home hex selection then confirmation',(){
    final source=file.readAsStringSync();
    expect(source.contains('globalHex~/6!=_currentHomeZone'),isTrue);
    expect(source.contains('if(_pendingSummonHex!=globalHex){'),isTrue);
    expect(source.contains('_pendingSummonHex=globalHex;'),isTrue);
    expect(source.contains('_confirmSummon(globalHex);'),isTrue);
    expect(source.contains('match.summonSelectedCoin()'),isTrue);
  });

  test('pass advances turn, resets actions, and handles round recovery',(){
    final source=file.readAsStringSync();
    expect(source.contains('if(!_mayaTurn){'),isTrue);
    expect(source.contains('_round+=1;'),isTrue);
    expect(source.contains('_allanCharge=math.min(5,_allanCharge+1);'),isTrue);
    expect(source.contains('_mayaTurn=!_mayaTurn;'),isTrue);
    expect(source.contains('_actions=3;'),isTrue);
    expect(source.contains('selectedHex=null;'),isTrue);
    expect(source.contains('onPressed:paused?null:onPass'),isTrue);
  });
}
