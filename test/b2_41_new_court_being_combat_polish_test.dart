import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.41 locks Being combat polish contracts', () {
    final court = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final art = File('lib/features/dula/presentation/being_battle_art.dart').readAsStringSync();

    expect(court, contains('Action and attack rings are Court-level overlays'));
    expect(court, contains("AttackRange.melee=>'MELEE'"));
    expect(court, contains("AttackRange.range1=>'RANGE 1'"));
    expect(court, contains("AttackRange.range2=>'RANGE 2'"));
    expect(court, contains('bounds.width*1.08'));
    expect(court, contains('bounds.height*1.02'));

    expect(art, contains('_idleController'));
    expect(art, contains('repeat(reverse: true)'));
    expect(art, contains('Alignment.bottomCenter'));
    expect(art, contains("'manananggal' =>"));
    expect(art, contains("'duwende' =>"));
  });
}
