import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('migrated gameplay HUD contract remains intact',(){
    expect(source.contains('int _allanCharge=3;'),isTrue);
    expect(source.contains('int _coinIndex=0;'),isTrue);
    expect(source.contains('ListView.separated('),isTrue);
    expect(source.contains('onPrevious:(){'),isTrue);
    expect(source.contains('onNext:(){'),isTrue);
    expect(source.contains('onSelectCoin:(i){'),isTrue);
  });

  test('round boundary restores Allan charge and actions',(){
    expect(source.contains('if(!_mayaTurn){'),isTrue);
    expect(source.contains('_round+=1;'),isTrue);
    expect(source.contains('_allanCharge=math.min(5,_allanCharge+1);'),isTrue);
    expect(source.contains('_actions=3;'),isTrue);
  });
}
