import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Acknowledge the real UI; never bypass the campaign/save or handoff path.
Future<void> finishK30TiyanakScene(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byKey(const Key('k30_scene_continue')).evaluate().isNotEmpty) break;
  }
  for (var panel = 0; panel < 4; panel++) {
    expect(find.byKey(const Key('k30_scene_continue')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('k30_panel_counter'))).data, '${panel + 1} / 4');
    await tester.tap(find.byKey(const Key('k30_scene_continue')));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  for (var frame = 0; frame < 40; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(find.byKey(const Key('k30_tiyanak_cinematic')), findsNothing);
  expect(tester.takeException(), isNull);
}
