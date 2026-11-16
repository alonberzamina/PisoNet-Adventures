import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.56 summon camera targets available summon hexes', () {
    final s = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(s.contains('_panToAvailableSummonHexes'), isTrue);
    expect(s.contains('_availableSummonHexes()'), isTrue);
    expect(s.contains('final minX = centers'), isTrue);
    expect(s.contains('Matrix4Tween'), isTrue);
  });

  test('B2.57 Affinity healing uses the approved +8 HP cap', () {
    final s = File('lib/features/dula/domain/dula_match_controller.dart').readAsStringSync();
    expect(s.contains('_applyZoneAffinityHealing()'), isTrue);
    expect(s.contains('beingHasZoneAffinity(b)'), isTrue);
    expect(s.contains('DudayAffinityResolver.matches('), isTrue);
    expect(s.contains('zone:courtDefinition.zones[index]'), isTrue);
    expect(s.contains('AffinityHealingPolicy.potential('), isTrue);
    final policy=File('lib/features/dula/domain/affinity_effect_type.dart').readAsStringSync();
    expect(policy.contains('if(type==AffinityEffectType.type1)return 8'),isTrue);
    expect(policy.contains('8*matched/zoneAffinities.length'),isTrue);
    expect(s.contains('lastZoneAffinityHeals'), isTrue);
  });

  test("B2.56 Dev's Tray is approved 12 coin roster", () {
    final s = File('lib/app/app_state.dart').readAsStringSync();
    for (final token in [
      "'being:aswang': 2", "'being:duwende': 2", "'being:sirena': 1",
      "'being:manananggal': 1", "'being:tikbalang': 1", "'being:kapre': 1",
      "'trap:snare_wire': 2", "'power:ipo_ipo': 1", "'trap:guardian_veil': 1",
    ]) { expect(s.contains(token), isTrue, reason: token); }
  });
}
