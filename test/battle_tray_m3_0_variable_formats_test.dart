import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(AppState state)=>AppStateScope(
  state:state,
  child:const MaterialApp(home:TrayScreen(testTray:false)),
);

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(()=>SharedPreferences.setMockInitialValues(<String,Object>{}));

  test('M3.0 existing trays initialize as Full 12',(){
    final state=AppState();
    expect(state.battleTrayFormat,BattleTrayFormat.full12);
    expect(state.selectedTrayCapacity,12);
    expect(state.trayCount,12);
    expect(state.isActiveTrayComplete,isTrue);

  });

  test('M3.0 supports exact 5, 8, and 12 capacities',(){
    final state=AppState();
    expect(BattleTrayFormat.values.map((format)=>format.capacity),[5,8,12]);
    for(final format in BattleTrayFormat.values){
      state.setBattleTrayFormat(format);
      expect(state.selectedTrayCapacity,format.capacity);
    }
  });

  test('M3.0 rejects a complete-size tray with no Being Coin',(){
    final state=AppState()
      ..setBattleTrayFormat(BattleTrayFormat.quick5)
      ..tray.clear();
    state.tray.addAll({
      'trap:snare_wire':2,
      'trap:guardian_veil':2,
      'power:ipo_ipo':1,
    });
    expect(state.trayCount,5);
    expect(state.hasBeingCoin,isFalse);
    expect(state.isActiveTrayComplete,isFalse);
  });

  test('M3.0 saves and restores the active format and exact Coin map',()async{
    final state=AppState()
      ..setBattleTrayFormat(BattleTrayFormat.quick5)
      ..tray.clear();
    state.tray.addAll({
      'being:aswang':2,
      'being:sirena':1,
      'trap:snare_wire':1,
      'power:ipo_ipo':1,
    });
    expect(await state.saveActiveBattleTray(),isTrue);

    final restored=AppState();
    await restored.loadBattleTray();
    expect(restored.battleTrayFormat,BattleTrayFormat.quick5);
    expect(restored.tray,state.tray);
    expect(restored.isActiveTrayComplete,isTrue);
  });

  testWidgets('M3.0 exposes Quick 5, Standard 8, and Full 12 selection',(tester)async{
    tester.view.physicalSize=const Size(1280,800);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state=AppState();
    await tester.pumpWidget(_host(state));
    await tester.pumpAndSettle();

    expect(find.text('QUICK 5'),findsOneWidget);
    expect(find.text('STANDARD 8'),findsOneWidget);
    expect(find.text('FULL 12'),findsOneWidget);
    await tester.tap(find.text('QUICK 5'));
    await tester.pump();
    expect(state.battleTrayFormat,BattleTrayFormat.quick5);
    expect(find.text('5 / 5'),findsOneWidget);
  });

  test('M3.0 keeps Dula vs AI on Full 12 until its later integration',(){
    final approved=File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(approved,contains('if(!state.isFullBattleTray)'));
    expect(approved,contains('Dula vs AI currently requires the FULL 12 Battle Tray format.'));
  });
}
