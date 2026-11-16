import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Accessibility A1.1 restores every saved preference',()async{
    SharedPreferences.setMockInitialValues(<String,Object>{});
    final first=AppState();
    await first.setTextScale(1.5);
    await first.setReduceMotion(true);
    await first.setHighContrast(true);
    await first.setColorVisionSupport(false);

    final restored=AppState();
    await restored.loadAccessibility();
    expect(restored.textScale,1.5);
    expect(restored.reduceMotion,isTrue);
    expect(restored.highContrast,isTrue);
    expect(restored.colorVisionSupport,isFalse);
  });

  test('Accessibility A1.1 clamps unsafe stored scale values',()async{
    SharedPreferences.setMockInitialValues(<String,Object>{
      'pisonet.accessibility.text_scale':9.0,
    });
    final state=AppState();
    await state.loadAccessibility();
    expect(state.textScale,1.5);
  });

  test('Accessibility A1.1 reset is durable',()async{
    SharedPreferences.setMockInitialValues(<String,Object>{
      'pisonet.accessibility.text_scale':2.0,
      'pisonet.accessibility.reduce_motion':true,
      'pisonet.accessibility.high_contrast':true,
      'pisonet.accessibility.color_vision_support':false,
    });
    final state=AppState();
    await state.loadAccessibility();
    await state.resetAccessibility();
    final restored=AppState();
    await restored.loadAccessibility();
    expect(restored.textScale,1.0);
    expect(restored.reduceMotion,isFalse);
    expect(restored.highContrast,isFalse);
    expect(restored.colorVisionSupport,isTrue);
  });
}
