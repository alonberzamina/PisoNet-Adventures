import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Court 15 M4 replaces audio-only control with full settings',(){
    expect(source,contains("tooltip:'Court Settings'"));
    expect(source,contains('class _CourtSettingsPanel extends StatelessWidget'));
    expect(source,contains("'COURT SETTINGS'"));
    expect(source,contains("_row('MUSIC'"));
    expect(source,contains("_row('SFX'"));
    expect(source,contains("_toggle('HEX BORDERS'"));
    expect(source,contains("_toggle('CAMERA LOCK'"));
    expect(source,contains("label:const Text('RETURN TO DULA')"));
  });

  test('Court 15 M4.1 settings never changes match pause or AI state',(){
    expect(source,contains('setState(()=>_showCourtSettings=!_showCourtSettings)'));
    expect(source,isNot(contains('_settingsWasPaused')));
    expect(source,isNot(contains('_showCourtSettings=true;_paused=true')));
  });

  test('Court 15 M4 persists camera and border preferences',(){
    expect(source,contains("_showHexBordersKey='pisonet.court15.show_hex_borders'"));
    expect(source,contains("_cameraLockKey='pisonet.court15.camera_locked'"));
    expect(source,contains('SharedPreferencesAsync().setBool(B1ForestTerrainPrototypeScreen._showHexBordersKey,value)'));
    expect(source,contains('SharedPreferencesAsync().setBool(B1ForestTerrainPrototypeScreen._cameraLockKey,value)'));
  });

  test('Court 15 M4 hides idle borders without hiding legal guidance',(){
    expect(source,contains('showHexBorders:_showHexBorders'));
    expect(source,contains('(showHexBorders || summonMode || trapDeployHexes.isNotEmpty ||'));
    expect(source,contains('legalMoveHexes.isNotEmpty || pendingAttack!=null)'));
  });
}
