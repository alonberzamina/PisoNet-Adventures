import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M2 uses the mythic tray and full-bleed Court 15 map',(){
    final tray=File('lib/features/home/presentation/tutorial_tray_screen.dart').readAsStringSync();
    final court=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

    expect(tray,contains('PisonetScreenScaffold'));
    expect(tray,contains("baybayin:'ᜀᜇᜎ᜔'"));
    expect(tray,contains('PRACTICE BATTLE TRAY'));
    expect(tray,contains('PisonetOrnateButton'));
    expect(tray,contains('opacity: deemphasized ? .62 : 1'));
    expect(tray,contains('tutorialMode: true'));
    expect(court,contains('(!widget.tutorialMode || _courtDefinition.usesHexEngagement)'));
  });
}
