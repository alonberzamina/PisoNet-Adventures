import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.2.3 aligns the exact-anchor contract with full-screen overlay',(){
    final testSource=File('test/tutorial_m3_2_exact_target_anchor_test.dart').readAsStringSync();
    expect(testSource,isNot(contains("contains('child:const IgnorePointer(')")));
    expect(testSource,contains("contains('return Positioned.fill(')"));
    expect(testSource,contains("contains('child:IgnorePointer(')"));
    expect(testSource,contains("contains('child:Stack(')"));
  });
}
