import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/presentation/settings_screen.dart';

void main() {
  final settings = File('lib/features/home/presentation/settings_screen.dart').readAsStringSync();

  test('Setting uses reusable live controls and textured responsive composition', () {
    expect(settings, contains('MythicBackdrop'));
    expect(settings, contains('OrnateFrame'));
    expect(settings, contains("MythicSlider(label: 'MUSIC'"));
    expect(settings, contains("MythicSlider(label: 'SFX'"));
    expect(settings, contains("MythicToggle(label: 'HAPTIC FEEDBACK'"));
    expect(settings, contains('MediaQuery.orientationOf(context)'));
  });

  test('Setting preserves approved category routes and Baybayin headers', () {
    for (final label in ['GAMEPLAY', 'ACCESSIBILITY', 'CONTROLS', 'LANGUAGE & DATA', 'ABOUT & SUPPORT']) {
      expect(settings, contains("title: '$label'"));
    }
    for (final baybayin in ['ᜆᜃ᜔ᜇ', 'ᜎᜇᜓ', 'ᜀᜃ᜔ᜐᜒᜐ᜔', 'ᜃᜓᜈ᜔ᜆ᜔ᜇᜓᜎ᜔', 'ᜏᜒᜃ', 'ᜆᜓᜎᜓᜅ᜔', 'ᜎᜋᜈ᜔']) {
      expect(settings, contains(baybayin));
    }
  });

  testWidgets('Setting renders without exceptions on phone portrait', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('AUDIO'), findsOneWidget);
    expect(find.text('GAMEPLAY'), findsOneWidget);
  });

  testWidgets('Setting renders two-pane composition in tablet landscape', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('PREFERENCES'), findsOneWidget);
    expect(find.text('TEST AUDIO'), findsOneWidget);
  });
}
