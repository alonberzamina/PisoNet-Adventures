import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main(){
  test('AF-M2.3 ships all approved Maya-right frames',(){
    for(var i=0;i<9;i++){
      final id=i.toString().padLeft(2,'0');
      expect(File('assets/beings/tiyanak_right_$id.png').existsSync(),isTrue);
    }
  });

  testWidgets('Kagat impact callback fires exactly once per serial',(tester)async{
    var impacts=0;
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:BeingBattleFigure(
      beingId:'tiyanak',ownerId:'player_a',hp:39,maxHp:39,
      attackPulse:1,attackId:'tiyanak_kagat',onAttackImpact:(){impacts++;},
    ))));
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:BeingBattleFigure(
      beingId:'tiyanak',ownerId:'player_a',hp:39,maxHp:39,
      attackPulse:2,attackId:'tiyanak_kagat',onAttackImpact:(){impacts++;},
    ))));
    await tester.pump(const Duration(milliseconds:520));
    expect(impacts,1);
    await tester.pump(const Duration(milliseconds:480));
    expect(impacts,1);
  });

  testWidgets('Diego-left does not consume the right-facing prototype',(tester)async{
    await tester.pumpWidget(const MaterialApp(home:Scaffold(body:BeingBattleFigure(
      beingId:'tiyanak',ownerId:'player_b',hp:39,maxHp:39,
      attackPulse:1,attackId:'tiyanak_kagat',
    ))));
    final images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_right_')),isFalse);
  });
}
