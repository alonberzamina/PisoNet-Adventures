import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('gameplay presentation shell remains present',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _GameplayStatusBar'),isTrue);
    expect(source.contains("_chip('R\$round')"),isTrue);
    expect(source.contains("_chip(mayaTurn?'MAYA':'DIEGO',accent:true)"),isTrue);
    expect(source.contains('_DayNightCycleMedallion('),isTrue);
    expect(source.contains('children:List.generate(maxActions'),isTrue);
    expect(source.contains("_chip('•\$actions')"),isFalse);
    expect(source.contains(r"_chip('${seconds~/60}:${(seconds%60).toString().padLeft(2,'0')}')"),isTrue);
    expect(source.contains("paused?'▶':'Ⅱ'"),isTrue);
  });

  test('gameplay shell preserves unified 30-hex hit detection',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
