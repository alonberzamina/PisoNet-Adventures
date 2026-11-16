import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> finishK32TiyanakIntroduction(WidgetTester tester, {int startLine = 0}) async {
  for (var frame = 0; frame < 40 &&
      find.byKey(const Key('k32_intro_continue')).evaluate().isEmpty; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  const speakers = <String>['Nanai', 'Boy', 'Aswang', 'Tiyanak'];
  for (var line = startLine; line < 4; line++) {
    expect(tester.widget<Text>(find.byKey(const Key('k32_speaker'))).data, speakers[line]);
    await tester.tap(find.byKey(const Key('k32_intro_continue')));
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  expect(find.byKey(const Key('k32_tiyanak_introduction')), findsNothing);
  expect(tester.takeException(), isNull);
}
