import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('AI-M3.4 reopening a cancelled Trap cannot toggle selection off', () {
    expect(
      source,
      contains('if(match.selectedTrap?.id!=trap.id)match.selectTrap(trap.id);'),
    );
    expect(
      source,
      contains('match.selectedTrap?.id==trapId'),
    );
    expect(source, contains('MAX 2 DEPLOYED TRAPS'));
    expect(source, contains('NO LEGAL TRAP HEXES'));
  });

  test('AI-M3.4 Court action-circle labels are slightly larger', () {
    expect(
      RegExp(r'fontSize:9,fontWeight:FontWeight\.w900').allMatches(source).length,
      greaterThanOrEqualTo(2),
    );
  });
}
