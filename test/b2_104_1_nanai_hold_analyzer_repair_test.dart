import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

  test('B2.104.1 keeps ordinary and caring Nanai feedback readable longer',(){
    expect(source,contains('Duration duration=const Duration(seconds:4)'));
    expect(source,contains("duration:const Duration(seconds:5)"));
    expect(source,contains("message.contains('NOT ENOUGH ALN') || message.contains('ONLY 1 TURN LEFT')"));
    expect(source,contains('const Duration(milliseconds:4500)'));
  });

  test('B2.104.1 removes the promoted runtimeMessage non-null assertion',(){
    expect(source,contains("runtimeMessage.contains('SUMMONING PHASE')"));
    expect(source,isNot(contains("runtimeMessage!.contains('SUMMONING PHASE')")));
  });
}
