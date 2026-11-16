import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/settings_screen.dart';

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
  testWidgets('UI-M29 Settings repairs reflow at approved viewports', (tester) async {
    for (final size in [const Size(393, 873), const Size(1280, 800)]) {
      await _render(tester, size, const SettingsScreen());
      expect(find.text('SETTINGS'), findsOneWidget);

      await _render(tester, size, const AccessibilitySettingsScreen());
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('REDUCE MOTION'), findsOneWidget);

      await _render(tester, size, const ControlsReferenceScreen());
      expect(find.text('TAP'), findsOneWidget);
      expect(find.text('OPEN ACTION RING'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    }
  });
}
