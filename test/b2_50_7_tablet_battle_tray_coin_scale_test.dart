import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('live New Court applies 45 percent tablet Battle Tray Coin boost only',(){
    expect(source.contains('final baseCoinScale='),isTrue);
    expect(source.contains('final coinScale=baseCoinScale *'),isTrue);
    expect(source.contains('widget.liveGameplay && !widget.tutorialMode && shortest>=650'),isTrue);
    expect(source.contains('?1.45'),isTrue);
    expect(source.contains(':1.0'),isTrue);
    expect(source.contains('uiScale:coinScale'),isTrue);
    expect(source.contains('height:68*coinScale'),isTrue);
  });
}
