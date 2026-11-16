import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/app/accessibility_text.dart';
import 'package:pisonet_adventures/features/home/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(AppState state)=>AppStateScope(
  state:state,
  child:AnimatedBuilder(
    animation:state,
    builder:(context,_)=>MaterialApp(
      builder:(context,child){
        final media=MediaQuery.of(context);
        final readingScale=state.textScale.clamp(1.0,1.5).toDouble();
        final interfaceScale=readingScale.clamp(1.0,1.25).toDouble();
        return AccessibilityScaleScope(
          readingScale:readingScale,
          interfaceScale:interfaceScale,
          tacticalScale:1,
          child:MediaQuery(
            data:media.copyWith(
            textScaler:TextScaler.linear(interfaceScale),
            disableAnimations:media.disableAnimations||state.reduceMotion,
            highContrast:media.highContrast||state.highContrast,
          ),
          child:child!,
          ),
        );
      },
      home:const AccessibilitySettingsScreen(),
    ),
  ),
);

Future<void> _render(WidgetTester tester,Size size,AppState state)async{
  tester.view.physicalSize=size;
  tester.view.devicePixelRatio=1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(state));
  await tester.pumpAndSettle();
  expect(tester.takeException(),isNull);
}

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Accessibility A1 reflows through phone and tablet viewports at 150 percent',(tester)async{
    for(final size in [const Size(320,568),const Size(740,360),const Size(800,1280),const Size(1280,800)]){
      final state=AppState()..textScale=1.5;
      await _render(tester,size,state);
      expect(find.text('ACCESSIBILITY'),findsOneWidget);
      expect(find.text('RESET TO DEFAULTS'),findsOneWidget);
    }
  });

  testWidgets('Accessibility A1 controls update global state',(tester)async{
    SharedPreferences.setMockInitialValues(<String,Object>{});
    final state=AppState();
    await _render(tester,const Size(393,873),state);
    await tester.tap(find.text('REDUCE MOTION'));
    await tester.pump();
    expect(state.reduceMotion,isTrue);
    await tester.tap(find.text('HIGH CONTRAST'));
    await tester.pump();
    expect(state.highContrast,isTrue);
    await tester.tap(find.text('COLOR-VISION SUPPORT'));
    await tester.pump();
    expect(state.colorVisionSupport,isFalse);
  });

  test('Accessibility A1 preferences persist and reset',()async{
    SharedPreferences.setMockInitialValues(<String,Object>{});
    final written=AppState();
    await written.setTextScale(1.5);
    await written.setReduceMotion(true);
    await written.setHighContrast(true);
    await written.setColorVisionSupport(false);
    final restored=AppState();
    await restored.loadAccessibility();
    expect(restored.textScale,1.5);
    expect(restored.reduceMotion,isTrue);
    expect(restored.highContrast,isTrue);
    expect(restored.colorVisionSupport,isFalse);
    await restored.resetAccessibility();
    expect(restored.textScale,1);
    expect(restored.reduceMotion,isFalse);
    expect(restored.highContrast,isFalse);
    expect(restored.colorVisionSupport,isTrue);
  });
}
