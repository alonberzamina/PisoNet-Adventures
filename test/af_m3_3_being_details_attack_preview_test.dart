import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/coins/presentation/coin_detail_screen.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main(){
  testWidgets('AF-M3.3 replaces attack placeholder with runtime animation',(tester)async{
    tester.view.physicalSize=const Size(393,873);
    tester.view.devicePixelRatio=1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state=AppState();
    await tester.pumpWidget(AppStateScope(
      state:state,
      child:const MaterialApp(
        home:CoinDetailScreen(coinKey:'being:tiyanak'),
      ),
    ));
    await tester.pumpAndSettle();

    final preview=find.widgetWithText(TextButton,'PREVIEW').first;
    await tester.ensureVisible(preview);
    await tester.tap(preview);
    await tester.pump();
    await tester.pump(const Duration(milliseconds:20));

    expect(find.text('Kagat Preview'),findsOneWidget);
    expect(find.byType(BeingBattleFigure),findsOneWidget);
    expect(find.text('VIDEO PREVIEW PLACEHOLDER'),findsNothing);
    expect(find.text('REPLAY'),findsOneWidget);
    expect(find.text('CLOSE'),findsOneWidget);
  });
}
