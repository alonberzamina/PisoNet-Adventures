import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.50.8 elemental ALLAN orb contract remains approved',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('// B2.50.8: ALN is presented as five standalone elemental orbs.'),isTrue);
    expect(source.contains('children:List.generate(5'),isTrue);
    expect(source.contains('_ElementalAllanOrb('),isTrue);
    expect(source.contains('charged:i<allanCharge'),isTrue);
  });
}
