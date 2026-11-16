import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/app/accessibility_text.dart';
import 'package:pisonet_adventures/features/coins/presentation/collection_screen.dart';

Widget _host(AppState state)=>AppStateScope(
  state:state,
  child:MaterialApp(
    builder:(context,child)=>AccessibilityScaleScope(
      readingScale:1.5,
      interfaceScale:1.25,
      tacticalScale:1,
      child:MediaQuery(
        data:MediaQuery.of(context).copyWith(textScaler:const TextScaler.linear(1.25)),
        child:child!,
      ),
    ),
    home:const CollectionScreen(),
  ),
);

Future<void> _render(WidgetTester tester,Size size)async{
  tester.view.physicalSize=size;
  tester.view.devicePixelRatio=1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(AppState()..textScale=1.5));
  await tester.pumpAndSettle();
  expect(tester.takeException(),isNull);
  expect(find.text('YOUR COINS'),findsOneWidget);
}

void main(){
  testWidgets('Collection supports 150 percent on phone portrait',(tester)async{
    await _render(tester,const Size(393,873));
  });

  testWidgets('Collection supports 150 percent on compact phone landscape',(tester)async{
    await _render(tester,const Size(740,360));
  });

  testWidgets('Collection supports 150 percent on tablet portrait',(tester)async{
    await _render(tester,const Size(800,1280));
  });

  testWidgets('Collection supports 150 percent on tablet landscape',(tester)async{
    await _render(tester,const Size(1280,800));
  });

  test('A1.2 makes Collection and Tray navigation scale-aware',(){
    final collection=File('lib/features/coins/presentation/collection_screen.dart').readAsStringSync();
    final tray=File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    expect(collection,contains('coinLabelAllowance'));
    expect(collection,contains('final navHeight=(compact?54.0:70.0)+(textScale-1)*36'));
    expect(tray,contains('final navHeight=(compact?54.0:70.0)+(textScale-1)*36'));
  });
}
