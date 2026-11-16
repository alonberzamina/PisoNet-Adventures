import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main(){
  test('B2.44 wires How to Play to Tutorial Tray and real New Court tutorial mode',(){
    final play=File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    final approved=File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    final tray=File('lib/features/home/presentation/tutorial_tray_screen.dart').readAsStringSync();
    final court=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(play,contains("ValueKey('how-to-play-button')"));
    expect(approved,contains('TutorialTrayScreen'));
    expect(tray,contains("ValueKey('tutorial-tray-coach')"));
    expect(tray,contains("ValueKey('start-tutorial-button')"));
    expect(tray,contains(RegExp(r'tutorialMode\s*:\s*true')));
    expect(tray,contains(RegExp(r"'trap:snare_wire'\s*:\s*1")));
    expect(tray,contains(RegExp(r"'power:ipo_ipo'\s*:\s*1")));
    expect(tray,contains(RegExp(r"'trap:guardian_veil'\s*:\s*1")));
    expect(court,contains('this.tutorialMode = false'));
    expect(court,contains('_NanaiPortrait('));
    expect(court,contains('_NanaiMessageBubble('));
    expect(court,contains('MANGKUKUALAM · NANAI'));
    expect(court,contains("tooltip:'Hide Nanai message'"));
    expect(court,contains("tooltip:'Show Nanai message'"));
  });
}
