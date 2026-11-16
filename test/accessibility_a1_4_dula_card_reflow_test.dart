import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/accessibility_text.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

Widget _host(Widget screen) => AppStateScope(
      state: AppState()..textScale = 1.5,
      child: MaterialApp(
        builder: (context, child) => AccessibilityScaleScope(
          readingScale: 1.5,
          interfaceScale: 1.25,
          tacticalScale: 1,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.25),
            ),
            child: child!,
          ),
        ),
        home: screen,
      ),
    );

Future<void> _render(
  WidgetTester tester,
  Size size,
  Widget screen,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(screen));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  final source = File(
    'lib/features/home/presentation/approved_screens.dart',
  ).readAsStringSync();

  test('A1.4 gives Dula card footers intrinsic room and fixed micro labels', () {
    expect(
      source,
      contains('constraints: const BoxConstraints(minHeight: 86)'),
    );
    expect(
      source,
      contains('role: AccessibilityTextRole.tactical'),
    );
  });

  for (final screen in <(String, Widget)>[
    ('connection', const DulaModeScreen()),
    ('online', const OnlineDulaScreen()),
    ('local', const LocalDulaScreen()),
  ]) {
    testWidgets('${screen.$1} cards support 150 percent on phone portrait', (
      tester,
    ) async {
      await _render(tester, const Size(393, 873), screen.$2);
    });

    testWidgets('${screen.$1} cards support 150 percent on tablet landscape', (
      tester,
    ) async {
      await _render(tester, const Size(1280, 800), screen.$2);
    });
  }
}
