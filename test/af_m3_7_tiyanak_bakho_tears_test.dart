import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main(){
  test('Bakho is player-facing while the compatible attack id is retained',(){
    final profile=combatProfileFor('tiyanak');
    final bakho=profile.attacks.singleWhere((attack)=>attack.id=='tiyanak_cry');
    expect(bakho.name,'Bakho');
    expect(bakho.description,contains('Unnatural weeping'));

    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court,contains('BAKHO — ALLIES CAN MOVE TO TIYANAK ZONE'));
  });

  testWidgets('Bakho tears remain visible through the readable effect window',(
    tester,
  )async{
    var pulse=0;
    Widget figure(String owner)=>MaterialApp(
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

    await tester.pumpWidget(figure('player_a'));
    pulse++;
    await tester.pumpWidget(figure('player_a'));
    await tester.pump(const Duration(milliseconds:1100));
    expect(find.byKey(tiyanakBakhoEffectKey),findsOneWidget);

    pulse++;
    await tester.pumpWidget(figure('player_b'));
    await tester.pump(const Duration(milliseconds:1100));
    expect(find.byKey(tiyanakBakhoEffectKey),findsOneWidget);
  });

  test('Bakho keeps gameplay identifiers for AI, Wi-Fi and saved matches',(){
    final profile=File('lib/data/prototype_combat_profiles.dart').readAsStringSync();
    final reducer=File(
      'lib/features/dula/local/local_dula_basic_action_reducer.dart',
    ).readAsStringSync();
    final codec=File(
      'lib/features/dula/domain/dula_match_snapshot_codec.dart',
    ).readAsStringSync();
    expect(profile,contains("id: 'tiyanak_cry', name: 'Bakho'"));
    expect(reducer,contains("attackId == 'tiyanak_cry'"));
    expect(codec,contains("'tiyanakCryZoneByPlayer'"));
  });
}
