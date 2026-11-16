import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/mythic_ui.dart';
import 'package:pisonet_adventures/app/pisonet_ui_architecture.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_ui.dart';

void main() {
  test('Story defeat and all Free outcomes use the same panel', () {
    final source = File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart')
      .readAsStringSync();
    final free = source.substring(source.indexOf('  Widget _buildFreeBattlePanel()'),
      source.indexOf('  SuroyBook1EndgameAuthoredRuntimeSeed?'));
    final story = source.substring(source.indexOf('  Widget _buildStoryDefeat()'),
      source.indexOf('  // M77.36K.10.15:'));
    for (final branch in [free, story]) {
      expect(branch, contains('return SuroyBattlePanel('));
      expect(branch, isNot(contains('TextStyle(')));
      expect(branch, isNot(contains('OrnateFrame(')));
    }
    expect(free, contains("'BATTLE PAUSED' : won ? 'VICTORY' : 'DEFEAT'"));
  });

  for (final size in [const Size(360, 640), const Size(640, 360)]) {
    testWidgets('shared overlays scroll and keep actions usable at $size with large text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final title in ['BATTLE PAUSED', 'VICTORY', 'DEFEAT']) {
        var pressed = 0;
        await tester.pumpWidget(MaterialApp(theme: buildMythicTheme(),
          home: MediaQuery(data: MediaQueryData(size: size,
            textScaler: TextScaler.linear(1.6)), child: Scaffold(
            body: Stack(fit: StackFit.expand, children: [
              const ColoredBox(key: Key('retained_backdrop'), color: Colors.black),
              const ModalBarrier(dismissible: false, color: Color(0x88000000)),
              SuroyBattlePanel(title: title,
                message: 'Stand together against the GABA. Keep your companions standing.',
                status: 'ROUND 12 · 3/4 ALLIES',
                error: 'A longer recovery message remains readable without covering the actions.',
                actions: [
                  PisonetOrnateButton(key: const Key('enabled_action'), primary: true,
                    label: 'RETRY ENCOUNTER', icon: Icons.replay_rounded,
                    onPressed: () => pressed++),
                  const PisonetOrnateButton(key: Key('disabled_action'),
                    label: 'PLEASE WAIT…', onPressed: null),
                ]),
            ])))));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('retained_backdrop')), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        expect(find.byType(OrnateFrame), findsOneWidget);
        expect(tester.widget<PisonetOrnateButton>(find.byKey(
          const Key('disabled_action'))).onPressed, isNull);
        await tester.ensureVisible(find.byKey(const Key('enabled_action')));
        await tester.tap(find.byKey(const Key('enabled_action')));
        await tester.pump();
        expect(pressed, 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets('Suroy controls preserve the app high-contrast palette', (tester) async {
    for (final highContrast in [false, true]) {
      final theme = buildMythicTheme(highContrast: highContrast);
      late ButtonStyle primary;
      late ButtonStyle secondary;
      await tester.pumpWidget(MaterialApp(theme: theme,
        home: Builder(builder: (context) {
          primary = SuroyUi.primaryButton(context);
          secondary = SuroyUi.secondaryButton(context, compact: true);
          return const SizedBox.shrink();
        })));
      await tester.pumpAndSettle();
      expect(primary.backgroundColor!.resolve({}),
        theme.filledButtonTheme.style!.backgroundColor!.resolve({}));
      expect(secondary.foregroundColor!.resolve({}),
        theme.outlinedButtonTheme.style!.foregroundColor!.resolve({}));
      expect(primary.minimumSize!.resolve({})!.height, 48);
      expect(secondary.minimumSize!.resolve({})!.height, 28);
    }
  });
}
