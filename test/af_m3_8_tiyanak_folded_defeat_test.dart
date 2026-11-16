import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

Widget _figure({
  required String owner,
  required bool defeated,
  bool reduceMotion=false,
})=>MaterialApp(
  builder:(context,child){
    final media=MediaQuery.of(context);
    return MediaQuery(
      data:media.copyWith(disableAnimations:reduceMotion),
      child:child!,
    );
  },
  home:Scaffold(
    body:BeingBattleFigure(
      key:ValueKey(owner),
      beingId:'tiyanak',
      ownerId:owner,
      hp:defeated?0:39,
      maxHp:39,
      defeated:defeated,
      showHpGauge:false,
      size:150,
    ),
  ),
);

void main(){
  test('AF-M3.8 locks the folded supernatural defeat contract',(){
    final contract=tiyanakAnimationContracts[TiyanakAnimationState.defeat]!;
    expect(contract.duration,const Duration(milliseconds:1400));
    expect(contract.frameCount,5);
  });

  test('defeat folds downward and preserves directional identity',(){
    final right=sampleTiyanakMotion(
      TiyanakAnimationState.defeat,.60,facesRight:true,
    );
    final left=sampleTiyanakMotion(
      TiyanakAnimationState.defeat,.60,facesRight:false,
    );
    expect(right.y,greaterThan(.09));
    expect(right.scaleY,lessThan(.70));
    expect(right.scaleX,greaterThan(1));
    expect(right.rotation,isNot(0));
    expect(left.rotation,-right.rotation);
    expect(left.x,-right.x);
  });

  testWidgets('both owners show the earth-toned folded defeat cue',(tester)async{
    for(final owner in ['player_a','player_b']){
      await tester.pumpWidget(_figure(owner:owner,defeated:false));
      await tester.pumpWidget(_figure(owner:owner,defeated:true));
      await tester.pump(const Duration(milliseconds:420));
      expect(find.byKey(tiyanakDefeatEffectKey),findsOneWidget);
    }
  });

  testWidgets('Reduce Motion completes defeat without traveling',(tester)async{
    await tester.pumpWidget(
      _figure(owner:'player_a',defeated:false,reduceMotion:true),
    );
    await tester.pumpWidget(
      _figure(owner:'player_a',defeated:true,reduceMotion:true),
    );
    await tester.pump();
    expect(find.byKey(tiyanakDefeatEffectKey),findsNothing);
    expect(tester.hasRunningAnimations,isFalse);
  });
}
