import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final home = File('lib/features/home/presentation/home_screen.dart').readAsStringSync();
  final play = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
  final approved = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('Home uses the shared responsive architecture and approved composition', () {
    expect(home, contains('PisonetResponsiveBuilder'));
    expect(home, contains('PisonetLayoutClass.tabletPortrait'));
    expect(home, contains('BoxConstraints(maxWidth: 620)'));
    for (final asset in ['home/play.jpg', 'home/account.jpg', 'home/battle_tray.jpg', 'home/setting.jpg']) {
      expect(home, contains(asset));
    }
  });

  test('Play preserves the approved portrait and landscape hierarchy', () {
    expect(play, contains('PisonetResponsiveBuilder'));
    expect(play, contains('final tabletPortrait'));
    expect(play, contains('BoxConstraints(maxWidth: 680)'));
    expect(play, contains('Expanded(flex: 47'));
    expect(play, contains('Expanded(\n                          flex: 53'));
    for (final asset in ['play/dula.jpg', 'play/dula_ai.jpg', 'play/suroy.jpg', 'play/how_to_play.jpg', 'play/dev_tray.jpg']) {
      expect(play, contains(asset));
    }
  });

  test('protected How to Play and development-only Dev Tray routes remain intact', () {
    expect(play, contains('openPage(context, const TutorialTrayScreen())'));
    expect(play, contains('if (DeveloperTrayEntry.visible)'));
    expect(play, contains('const DevTrayHubScreen()'));
    expect(approved, contains('const TrayScreen(testTray: true)'));
  });
}
