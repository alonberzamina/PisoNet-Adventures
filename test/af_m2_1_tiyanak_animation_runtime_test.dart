import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

void main(){
  test('AF-M2.1 locks Tiyanak timing and Kagat impact marker',(){
    expect(tiyanakAnimationContracts[TiyanakAnimationState.moveNormal]!.duration,const Duration(milliseconds:875));
    expect(tiyanakAnimationContracts[TiyanakAnimationState.kagat]!.impactProgress,.56);
    expect(tiyanakAnimationContracts[TiyanakAnimationState.kagat]!.frameCount,9);
  });

  test('Maya-right and Diego-left motion remains directional',(){
    final maya=sampleTiyanakMotion(TiyanakAnimationState.kagat,.5,facesRight:true);
    final diego=sampleTiyanakMotion(TiyanakAnimationState.kagat,.5,facesRight:false);
    expect(maya.x,greaterThan(0));
    expect(diego.x,lessThan(0));
    expect(maya.scaleX,diego.scaleX);
    expect(maya.scaleY,diego.scaleY);
  });

  test('idle has long stillness and reduced motion is stable',(){
    final still=sampleTiyanakMotion(TiyanakAnimationState.idle,.5,facesRight:true);
    final reduced=sampleTiyanakMotion(TiyanakAnimationState.moveNormal,.5,facesRight:true,reduceMotion:true);
    expect(still.x,0);
    expect(still.y,0);
    expect(reduced.x,0);
    expect(reduced.y,0);
  });

  testWidgets('Court figure accepts Tiyanak move and Kagat triggers',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:Scaffold(body:BeingBattleFigure(
      beingId:'tiyanak',ownerId:'player_a',hp:39,maxHp:39,
      movePulse:1,attackPulse:1,attackId:'tiyanak_kagat',
    ))));
    expect(find.byType(BeingBattleFigure),findsOneWidget);
    await tester.pump(const Duration(milliseconds:900));
  });

}
