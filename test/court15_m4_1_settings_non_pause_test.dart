import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Court Settings is independent from the match pause system',(){
    expect(source,contains('setState(()=>_showCourtSettings=!_showCourtSettings)'));
    expect(source,isNot(contains('_settingsWasPaused')));
    expect(source,isNot(contains('_showCourtSettings=true;_paused=true')));
    expect(source,contains("label:const Text('RETURN TO DULA')"));
  });

  test('dedicated Court pause control remains available for future Online Dula',(){
    expect(source,contains('final willPause=!_paused'));
    expect(source,contains('setState(()=>_paused=willPause)'));
  });
}
