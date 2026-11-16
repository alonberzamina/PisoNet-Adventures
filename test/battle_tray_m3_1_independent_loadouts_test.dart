import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _setTray(AppState state,Map<String,int> coins){
  state.tray
    ..clear()
    ..addAll(coins);
}

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(()=>SharedPreferences.setMockInitialValues(<String,Object>{}));

  test('M3.1 formats keep independent Coin compositions',(){
    final state=AppState();
    final originalFull=Map<String,int>.from(state.tray);

    state.setBattleTrayFormat(BattleTrayFormat.quick5);
    expect(state.tray,{'being:aswang':2,'being:duwende':2,'being:sirena':1});
    _setTray(state,{'being:aswang':2,'being:sirena':1,'trap:snare_wire':2});

    state.setBattleTrayFormat(BattleTrayFormat.standard8);
    expect(state.tray,{'being:aswang':2,'being:duwende':2,'being:sirena':1,'being:manananggal':1,'being:tikbalang':1,'being:kapre':1});
    _setTray(state,{
      'being:duwende':2,'being:tiyanak':2,'being:kapre':2,'power:ipo_ipo':2,
    });

    state.setBattleTrayFormat(BattleTrayFormat.full12);
    expect(state.tray,originalFull);
    state.setBattleTrayFormat(BattleTrayFormat.quick5);
    expect(state.tray,{'being:aswang':2,'being:sirena':1,'trap:snare_wire':2});
    state.setBattleTrayFormat(BattleTrayFormat.standard8);
    expect(state.tray,{
      'being:duwende':2,'being:tiyanak':2,'being:kapre':2,'power:ipo_ipo':2,
    });
  });

  test('M3.1 saves and restores all three loadouts independently',()async{
    final state=AppState();
    state.setBattleTrayFormat(BattleTrayFormat.quick5);
    _setTray(state,{'being:aswang':2,'being:sirena':1,'trap:snare_wire':2});
    expect(await state.saveActiveBattleTray(),isTrue);

    state.setBattleTrayFormat(BattleTrayFormat.standard8);
    _setTray(state,{
      'being:duwende':2,'being:tiyanak':2,'being:kapre':2,'power:ipo_ipo':2,
    });
    expect(await state.saveActiveBattleTray(),isTrue);

    state.setBattleTrayFormat(BattleTrayFormat.full12);
    expect(await state.saveActiveBattleTray(),isTrue);

    final restored=AppState();
    await restored.loadBattleTray();
    expect(restored.battleTrayFormat,BattleTrayFormat.full12);
    expect(restored.trayCount,12);
    expect(restored.trayForFormat(BattleTrayFormat.quick5),{
      'being:aswang':2,'being:sirena':1,'trap:snare_wire':2,
    });
    expect(restored.trayForFormat(BattleTrayFormat.standard8),{
      'being:duwende':2,'being:tiyanak':2,'being:kapre':2,'power:ipo_ipo':2,
    });
  });

  test('M3.1 migrates an M3.0 single saved tray into its saved format',()async{
    SharedPreferences.setMockInitialValues({
      'pisonet.battle_tray.format':'quick5',
      'pisonet.battle_tray.coins':'{"being:aswang":2,"being:sirena":1,"trap:snare_wire":2}',
    });
    final state=AppState();
    await state.loadBattleTray();
    expect(state.battleTrayFormat,BattleTrayFormat.quick5);
    expect(state.trayCount,5);
    expect(state.trayForFormat(BattleTrayFormat.full12).values.fold(0,(a,b)=>a+b),12);
  });

  test('M3.1 still requires one Being in every independently saved tray',()async{
    final state=AppState()..setBattleTrayFormat(BattleTrayFormat.quick5);
    _setTray(state,{
      'trap:snare_wire':2,'trap:guardian_veil':2,'power:ipo_ipo':1,
    });
    expect(await state.saveActiveBattleTray(),isFalse);
  });

  test('M3.1 saving one format does not persist unsaved edits from another',()async{
    final state=AppState()..setBattleTrayFormat(BattleTrayFormat.quick5);
    _setTray(state,{'being:aswang':2,'being:sirena':1,'trap:snare_wire':2});
    expect(await state.saveActiveBattleTray(),isTrue);

    state.remove('trap:snare_wire');
    state.setBattleTrayFormat(BattleTrayFormat.full12);
    expect(await state.saveActiveBattleTray(),isTrue);

    final restored=AppState();
    await restored.loadBattleTray();
    expect(restored.trayForFormat(BattleTrayFormat.quick5),{
      'being:aswang':2,'being:sirena':1,'trap:snare_wire':2,
    });
  });
}
