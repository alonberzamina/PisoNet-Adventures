import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.2.1 keeps hollow halo opacity as a valid ternary',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source,contains('alpha:clearCenter ? .035 : .08+.08*pulse'));
    expect(source,isNot(contains('clearCenter?.035')));
    expect(source,contains('_NanaiAlitaptapGuide(clearCenter:true)'));
    expect(source,contains('CompositedTransformFollower('));
  });
}
