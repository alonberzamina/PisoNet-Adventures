import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/aswang_animation_runtime.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

Widget _figure({required int pulse,required String attackId})=>MaterialApp(
  home:Scaffold(
    body:BeingBattleFigure(
      beingId:'aswang',
      ownerId:'player_a',
      hp:125,
      maxHp:125,
      attackPulse:pulse,
      attackId:attackId,
      showHpGauge:false,
      size:160,
    ),
  ),
);

void main(){
  test('Aswang contracts preserve the approved attack identities',(){
    final kalmot=aswangAnimationContracts[AswangAnimationState.kalmot]!;
    final tikTik=aswangAnimationContracts[AswangAnimationState.tikTik]!;
    expect(kalmot.duration,const Duration(milliseconds:820));
    expect(kalmot.impactProgress,.54);
    expect(tikTik.duration,const Duration(milliseconds:1040));
    expect(tikTik.releaseProgress,.34);
    expect(tikTik.impactProgress,.72);
  });

  test('directional samples lead toward the opposing side',(){
    final maya=sampleAswangMotion(
      AswangAnimationState.kalmot,.54,facesRight:true,
    );
    final diego=sampleAswangMotion(
      AswangAnimationState.kalmot,.54,facesRight:false,
    );
    expect(maya.x,greaterThan(0));
    expect(diego.x,lessThan(0));
    expect(maya.x,-diego.x);
  });

  test('Reduced Motion removes travel while retaining deterministic state',(){
    final sample=sampleAswangMotion(
      AswangAnimationState.tikTik,.72,
      facesRight:true,
      reduceMotion:true,
    );
    expect(sample.x,0);
    expect(sample.y,0);
    expect(sample.rotation,0);
  });

  testWidgets('Kalmot and Tik-Tik expose distinct readable effects',(tester)async{
    await tester.pumpWidget(_figure(pulse:0,attackId:'aswang_claw'));
    await tester.pumpWidget(_figure(pulse:1,attackId:'aswang_claw'));
    await tester.pump(const Duration(milliseconds:410));
    expect(find.byKey(aswangKalmotEffectKey),findsOneWidget);

    await tester.pumpWidget(_figure(pulse:2,attackId:'aswang_pounce'));
    await tester.pump(const Duration(milliseconds:210));
    expect(find.byKey(aswangTikTikEffectKey),findsOneWidget);
  });
}
