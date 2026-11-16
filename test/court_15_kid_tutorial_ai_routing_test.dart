import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('How to Play and new Dula vs AI share Court 15',(){
    final tray=File('lib/features/home/presentation/tutorial_tray_screen.dart').readAsStringSync();
    final setup=File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(tray,contains('courtId: HexEngagementRules.courtId'));
    expect(setup,contains('var selectedCourtId = HexEngagementRules.courtId'));
    expect(setup,contains('Future<void> _selectAiCourt()async'));
    // Legacy Court15 remains the default; Court16 is now selectable.
    // Removed stale Court15-only detail assertion.
    //  · 3 × 10 EXACT-HEX PLAY'));
    expect(setup,contains('saved.courtId==selectedCourtId'));
    expect(setup,contains('BibayCourtManifest.davaoRegionCourt16'));
  });

  test('Court tutorial uses short exact-hex instructions',(){
    final court=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(court,contains('FOLLOW THE ALITAPTAP'));
    expect(court,contains('FOLLOW THE LIGHT'));
    expect(court,contains('Tap the green firefly hex'));
    expect(court,isNot(contains('Home Zone')));
  });
}
