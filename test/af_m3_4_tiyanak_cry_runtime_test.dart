import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

void main(){
  test('AF-M3.4 locks dedicated Tiyanak Bakho pacing and release',(){
    final contract=tiyanakAnimationContracts[TiyanakAnimationState.cry]!;
    expect(contract.duration,const Duration(milliseconds:1800));
    expect(contract.frameCount,5);
    expect(contract.releaseProgress,.52);
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court,contains("_lastAttackIdByInstance[being.instanceId]=attack.id"));
    expect(court,contains("_attackPulseByInstance[being.instanceId]"));
  });

  testWidgets('Bakho uses directional Tiyanak figure and tear effect',(tester)async{
    var pulse=0;
    Widget build(String owner)=>MaterialApp(
      home:Scaffold(
        body:BeingBattleFigure(
          beingId:'tiyanak',
          ownerId:owner,
          hp:39,
          maxHp:39,
          attackPulse:pulse,
          attackId:'tiyanak_cry',
          showHpGauge:false,
          size:150,
        ),
      ),
    );

    await tester.pumpWidget(build('player_a'));
    pulse++;
    await tester.pumpWidget(build('player_a'));
    await tester.pump(const Duration(milliseconds:1000));
    expect(find.byKey(tiyanakBakhoEffectKey),findsOneWidget);
    var images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_right_')),isTrue);

    pulse++;
    await tester.pumpWidget(build('player_b'));
    await tester.pump(const Duration(milliseconds:1000));
    expect(find.byKey(tiyanakBakhoEffectKey),findsOneWidget);
    images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_left_')),isTrue);
  });
}
