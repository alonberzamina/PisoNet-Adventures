import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

void main(){
  test('AF-M3.2 locks Tae Throw timing and release marker',(){
    final contract=tiyanakAnimationContracts[TiyanakAnimationState.taeThrow]!;
    expect(contract.duration,const Duration(milliseconds:1050));
    expect(contract.frameCount,6);
    expect(contract.releaseProgress,.58);
  });

  test('AF-M3.2 ships both Tae Throw directions',(){
    for(final direction in ['right','left']){
      for(var i=0;i<6;i++){
        final id=i.toString().padLeft(2,'0');
        expect(
          File('assets/beings/tiyanak_tae_${direction}_$id.png').existsSync(),
          isTrue,
          reason:'$direction Tae frame $id',
        );
      }
    }
  });

  testWidgets('Maya Tae Throw selects right atlas and releases projectile',(tester)async{
    Widget figure(int pulse)=>MaterialApp(home:Scaffold(body:BeingBattleFigure(
      beingId:'tiyanak',ownerId:'player_a',hp:39,maxHp:39,
      attackPulse:pulse,attackId:'tiyanak_tae_throw',
    )));
    await tester.pumpWidget(figure(1));
    await tester.pumpWidget(figure(2));
    await tester.pump(const Duration(milliseconds:650));
    final images=tester.widgetList<Image>(find.byType(Image));
    expect(
      images.any((image)=>image.image.toString().contains('tiyanak_tae_right_')),
      isTrue,
    );
    expect(find.byKey(tiyanakTaeProjectileEffectKey),findsOneWidget);
  });

  testWidgets('Diego Tae Throw selects independently drawn left atlas',(tester)async{
    Widget figure(int pulse)=>MaterialApp(home:Scaffold(body:BeingBattleFigure(
      beingId:'tiyanak',ownerId:'player_b',hp:39,maxHp:39,
      attackPulse:pulse,attackId:'tiyanak_tae_throw',
    )));
    await tester.pumpWidget(figure(1));
    await tester.pumpWidget(figure(2));
    await tester.pump(const Duration(milliseconds:650));
    final images=tester.widgetList<Image>(find.byType(Image));
    expect(
      images.any((image)=>image.image.toString().contains('tiyanak_tae_left_')),
      isTrue,
    );
    expect(find.byKey(tiyanakTaeProjectileEffectKey),findsOneWidget);
  });
}
