import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

void main(){
  test('AF-M2.5 ships both independently constructed directions',(){
    for(final direction in ['right','left']){
      for(var i=0;i<9;i++){
        final id=i.toString().padLeft(2,'0');
        expect(
          File('assets/beings/tiyanak_${direction}_$id.png').existsSync(),
          isTrue,
          reason:'$direction frame $id',
        );
      }
    }
  });

  test('left atlas uses the approved Tiyanak-only occupancy and pivot',(){
    expect(tiyanakLeftFrameOccupancyScale,1.28);
    expect(tiyanakLeftFramePivotAlignment,const Alignment(0,.792));
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.kagat]!.impactProgress,
      .56,
    );
  });

  testWidgets('ownership selects the correct directional atlas',(tester)async{
    Future<void> pumpOwner(String owner)async{
      await tester.pumpWidget(MaterialApp(home:Scaffold(body:BeingBattleFigure(
        beingId:'tiyanak',ownerId:owner,hp:39,maxHp:39,
      ))));
    }

    await pumpOwner('player_a');
    var images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_right_')),isTrue);
    expect(images.any((image)=>image.image.toString().contains('tiyanak_left_')),isFalse);

    await pumpOwner('player_b');
    images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_left_')),isTrue);
    expect(images.any((image)=>image.image.toString().contains('tiyanak_right_')),isFalse);
  });
}
