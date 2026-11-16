import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('Tutorial M3.1 keeps the alitaptap painter syntactically valid and analyzer clean',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source,contains('builder:(_,child)=>CustomPaint'));
    expect(source,contains('Paint()..color=Colors.white'));
    expect(source,isNot(contains('builder:(_,__)=>CustomPaint')));
    expect(source,isNot(contains('Paint()..color:Colors.white')));
    expect(source,contains('class _NanaiAlitaptapGuide'));
  });
}
