import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/mythic_ui.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_free_battle_screen.dart';

void main() {
  final cases = <(Size, double, int)>[
    (const Size(320, 568), 1, 1),
    (const Size(360, 640), 1, 1),
    (const Size(768, 1024), 1, 2),
    (const Size(1280, 800), 1, 3),
    (const Size(844, 390), 1, 2),
    (const Size(360, 640), 1.8, 1),
  ];
  for (final (size, scale, columns) in cases) {
    testWidgets('Free menu adapts to $size, text scale $scale', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(theme: buildMythicTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!),
        home: const SuroyFreeBattleScreen()));
      await tester.pumpAndSettle();
      final first = tester.getRect(find.byKey(const Key('free_battle_card_davao')));
      final second = tester.getRect(find.byKey(const Key('free_battle_card_biringan')));
      final third = tester.getRect(find.byKey(const Key('free_battle_card_siquijor')));
      // Font metrics and wrapping may increase height on narrow displays.
      // Require cards to fit horizontally rather than imposing a height cap.
      for (final rect in [first, second, third]) {
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(size.width));
      }
      if (columns == 1) {
        expect(first.left, closeTo(second.left, .1));
        expect(second.top, greaterThan(first.bottom));
      } else {
        expect(first.top, closeTo(second.top, .1));
        expect(second.left, greaterThan(first.right));
        if (columns == 3) {
          expect(third.top, closeTo(first.top, .1));
          expect(third.left, greaterThan(second.right));
          expect(third.bottom, lessThan(size.height));
        } else {
          expect(third.top, greaterThan(first.bottom));
        }
      }
      for (final id in ['davao', 'biringan', 'siquijor']) {
        final action = find.byKey(Key('free_battle_start_$id'));
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        expect(action.hitTestable(), findsOneWidget);
        final target = tester.getSize(action);
        expect(target.width, greaterThanOrEqualTo(48));
        expect(target.height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('difficulty selection remains usable in the compact header', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(theme: buildMythicTheme(),
      home: const SuroyFreeBattleScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('free_battle_difficulty')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HARD').last);
    await tester.pumpAndSettle();
    expect(find.text('HARD'), findsOneWidget);
    for (final id in ['davao', 'biringan', 'siquijor']) {
      expect(find.byKey(Key('free_battle_start_$id')).hitTestable(), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
