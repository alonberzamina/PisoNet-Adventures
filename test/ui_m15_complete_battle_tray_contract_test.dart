import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final tray = File(
    'lib/features/home/presentation/play_screen.dart',
  ).readAsStringSync();

  test('UI-M15 player Battle Tray includes its cosmetic device', () {
    expect(tray, contains('SummoningDeviceArtwork('));
    expect(tray, contains("'SUMMONING DEVICE'"));
    expect(tray, contains("'COSMETIC ONLY'"));
    expect(tray, contains("changeDeviceButton(label: 'CHANGE DEVICE')"));
  });

  test('UI-M15 preserves carousel editing and Collection access', () {
    expect(tray, contains('TAP TO FLIP  •  HOLD FOR DETAILS, REPLACE OR REMOVE'));
    expect(tray, contains("label: 'OPEN COLLECTION'"));
    expect(tray, contains("label: 'DETAILS'"));
    expect(tray, contains("label: 'REPLACE'"));
    expect(tray, contains("label: 'REMOVE'"));
  });

  test('UI-M15 exposes the complete Battle Tray validation protocol', () {
    expect(tray, contains("'TRAY CHECK'"));
    expect(tray, contains("label: 'SUMMONING DEVICE EQUIPPED'"));
    expect(tray, contains("label: 'COLLECTION OWNERSHIP VERIFIED'"));
    expect(tray, contains("label: 'RANKED ELIGIBLE'"));
  });

  test('UI-M15 saves the active tray instead of launching player modes', () {
    expect(tray, contains("label: 'SAVE ACTIVE BATTLE TRAY'"));
    expect(tray, contains("saved?'ACTIVE BATTLE TRAY SAVED':'BATTLE TRAY COULD NOT BE SAVED'"));
    expect(tray, contains('if (!widget.testTray)'));
  });

  test('UI-M15 separates phone and tablet-landscape composition', () {
    expect(tray, contains('if (tabletLandscape)'));
    expect(tray, contains('Expanded(flex: 7, child: carouselPanel)'));
    expect(tray, contains('if (portraitPhone) ...['));
    expect(tray, contains('return SingleChildScrollView('));
    expect(tray, contains('final compactDevice = deviceConstraints.maxWidth < 430'));
  });
}
