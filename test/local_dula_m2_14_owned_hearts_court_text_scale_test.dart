import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/court15_heart_hud_visibility.dart';

void main(){
  test('M2.14 keeps device-owner Hearts independent of the active turn',(){
    expect(Court15HeartHudVisibility.shouldShow(
      locallyOwned:true,
      directTarget:false,
      attackHeld:false,
      impact:false,
    ),isTrue);
    expect(Court15HeartHudVisibility.shouldShow(
      locallyOwned:false,
      directTarget:false,
      attackHeld:false,
      impact:false,
    ),isFalse);
    expect(Court15HeartHudVisibility.shouldShow(
      locallyOwned:false,
      directTarget:true,
      attackHeld:false,
      impact:false,
    ),isTrue);
  });

  test('M2.14 binds Local Dula Hearts to the physical player identity',(){
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court,contains(
      '?widget.localDulaSession!.localMatchPlayerId',
    ));
    expect(court,contains(
      "locallyOwned:localHeartPlayerId=='player_a'",
    ));
    expect(court,contains(
      "locallyOwned:localHeartPlayerId=='player_b'",
    ));
    expect(court,isNot(contains('activeTurn:_displayMayaTurn')));
    expect(court,isNot(contains('activeTurn:!_displayMayaTurn')));
  });

  test('M2.14 Court Text Scale shares the persistent AppState setting',(){
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court,contains(
      'dependOnInheritedWidgetOfExactType<AppStateScope>()',
    ));
    expect(court,contains(
      'textScale:appState?.textScale??1',
    ));
    expect(court,contains(
      'onTextScale:(value)=>appState?.setTextScale(value)',
    ));
    expect(court,contains("label:'Court text scale'"));
    expect(court,contains('min:1'));
    expect(court,contains('max:1.5'));
    expect(court,contains('divisions:2'));
    expect(court,contains('SingleChildScrollView('));
  });
}
