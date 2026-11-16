import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

Widget _host(Widget screen) => AppStateScope(
      state: AppState(),
      child: MaterialApp(home: screen),
    );

Future<void> _render(WidgetTester tester, Size size, Widget screen) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(screen));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('UI-M28.1 Account empty states reflow responsively', (tester) async {
    for (final size in [const Size(393, 873), const Size(1280, 800)]) {
      await _render(tester, size, const RankSeasonScreen());
      expect(find.text('UNRANKED'), findsWidgets);
      expect(find.text('RANKED MATCHES'), findsOneWidget);

      await _render(tester, size, const DulaRecordScreen());
      expect(find.text('NO COMPLETED DULA'), findsOneWidget);
      expect(find.text('MATCHES'), findsOneWidget);

      await _render(tester, size, const AchievementsScreen());
      expect(find.text('YOUR JOURNEY BEGINS'), findsOneWidget);
      expect(find.text('COMPLETION'), findsOneWidget);
    }
  });
}
