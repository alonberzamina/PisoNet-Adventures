import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final state=File('lib/app/app_state.dart').readAsStringSync();
  final app=File('lib/app/pisonet_adventures_app.dart').readAsStringSync();
  final settings=File('lib/features/home/presentation/settings_screen.dart').readAsStringSync();

  test('Accessibility A1 is persistent and globally applied',(){
    expect(state,contains("pisonet.accessibility.text_scale"));
    expect(state,contains('Future<void> loadAccessibility()'));
    expect(state,contains('await SharedPreferences.getInstance()'));
    expect(state,isNot(contains('SharedPreferencesAsync')));
    expect(app,contains('textScaler:TextScaler.linear(interfaceScale)'));
    expect(app,contains('readingScale:readingScale'));
    expect(app,contains('disableAnimations:media.disableAnimations||_state.reduceMotion'));
    expect(app,contains('highContrast:media.highContrast||_state.highContrast'));
  });

  test('Accessibility A1 uses clear controls and descriptions',(){
    expect(settings,contains("label:'COLOR-VISION SUPPORT'"));
    expect(settings,contains("label:'RESET TO DEFAULTS'"));
    expect(settings,contains('min:1'));
    expect(settings,contains('max:1.5'));
    expect(settings,contains('divisions:2'));
    expect(settings,contains("label:'Text scale'"));
  });
}
