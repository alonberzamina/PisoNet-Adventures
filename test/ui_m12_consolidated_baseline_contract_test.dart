import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final home = File('lib/features/home/presentation/home_screen.dart').readAsStringSync();
  final play = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
  final approved = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
  final approvedUpper = approved.toUpperCase();
  final settings = File('lib/features/home/presentation/settings_screen.dart').readAsStringSync();
  final architecture = File('lib/app/pisonet_ui_architecture.dart').readAsStringSync();

  test('UI-M12 retains the approved top-level Home destinations', () {
    for (final destination in ['PLAY', 'ACCOUNT', 'BATTLE TRAY', 'SETTING']) {
      expect(home, contains(destination));
    }
    for (final asset in ['home/play.jpg', 'home/account.jpg', 'home/battle_tray.jpg', 'home/setting.jpg']) {
      expect(home, contains(asset));
    }
  });

  test('UI-M12 retains the approved Play modes and development boundary', () {
    for (final mode in ['DULA', 'DULA VS AI', 'SUROY', 'HOW TO PLAY', "DEV'S TRAY"]) {
      expect(play, contains(mode));
    }
    expect(play, contains('DeveloperTrayEntry.visible'));
    expect(play, contains('const DevTrayHubScreen()'));
    expect(approved, contains('kDebugMode'));
    expect(approved, contains('const TrayScreen(testTray: true)'));
  });

  test('UI-M12 retains all responsive approved screen suites', () {
    for (final screen in [
      'AccountScreen',
      'AccountAccessScreen',
      'AccountFormScreen',
      'AccountRecoveryScreen',
      'BattleTrayHubScreen',
      'SummoningDeviceScreen',
      'DulaModeScreen',
      'OnlineDulaScreen',
      'LocalDulaScreen',
      'MatchPreparationScreen',
      'DulaAiScreen',
      'AiSetupScreen',
      'SuroyScreen',
      'SuroyMapScreen',
      'SuroyTrayScreen',
      'DevTrayHubScreen',
      'DevTestSettingsScreen',
      'LegalReaderScreen',
      'PisonetSystemStateScreen',
      'AdventureResultScreen',
    ]) {
      expect(approved, contains('class $screen'));
    }
  });

  test('UI-M12 retains approved terminology and cosmetic device rules', () {
    expect(approved, contains('INITIAL ENERGY'));
    expect(approved, contains('COSMETIC ONLY'));
    expect(approvedUpper, contains('BISIG'));
    expect(approvedUpper, contains('ANGKOL'));
    expect(approvedUpper, isNot(contains('ALLAN COINSLOT')));
  });

  test('UI-M12 retains authentication, legal and progress-preservation contracts', () {
    for (final text in [
      'SIGN IN TO USE ONLINE DULA',
      'CONFIRM PASSWORD',
      'DISPLAY NAME',
      'ALREADY HAVE AN ACCOUNT?',
      'TERMS OF SERVICE',
      'PRIVACY POLICY',
      'local Collection, Battle Tray and Suroy progress',
    ]) {
      expect(approved, contains(text));
    }
    expect(settings, contains('TERMS OF SERVICE'));
    expect(settings, contains('PRIVACY POLICY'));
  });

  test('UI-M12 retains shared responsiveness and Baybayin header architecture', () {
    expect(architecture, contains('enum PisonetLayoutClass'));
    expect(architecture, contains('class PisonetResponsiveBuilder'));
    expect(architecture, contains('class PisonetScreenScaffold'));
    expect(architecture, contains('class OrnateFrame'));
    expect(architecture, contains('baybayin'));
  });

  test('UI-M12 overlay does not replace protected presentation files', () {
    expect(File('lib/features/home/presentation/tutorial_tray_screen.dart').existsSync(), isTrue);
    expect(File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').existsSync(), isTrue);
  });
}
