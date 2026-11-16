import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.10.1 uses material long-press feedback',(){
    expect(source,isNot(contains("import 'package:flutter/services.dart';")));
    expect(source,contains('Feedback.forLongPress(context)'));
  });

  test('Tutorial M3.10.1 encloses finisher movement condition',(){
    expect(source,contains(')){\n              _tutorialFinisherMoved=true;'));
  });

  test('Tutorial M3.10.1 removes unused Alitaptap modes',(){
    expect(source,isNot(contains('this.attack=false')));
    expect(source,isNot(contains('this.travel=false')));
    expect(source,isNot(contains('final bool attack;')));
    expect(source,isNot(contains('final bool travel;')));
  });
}
