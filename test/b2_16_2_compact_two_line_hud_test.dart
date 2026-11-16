import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('gameplay HUD keeps one top bar and one bottom gauntlet bar',(){
    expect(source.contains('class _GameplayStatusBar'),isTrue);
    expect(source.contains('class _CompactBottomHud'),isTrue);
    // B2.54.2: validate the live floating HUD contract rather than retired helper source.
    expect(source.contains('class _DayNightCycleMedallion'),isTrue);
    expect(source.contains('required this.maxActions'),isTrue);
    expect(source.contains('children:List.generate(maxActions'),isTrue);
    expect(source.contains('chargedColors:const ['),isTrue);
    // B2.56.1: do not assert that the literal ALLAN never appears anywhere in
    // source; gameplay feedback/comments may legitimately use the word. The HUD
    // contract is instead protected by the orb renderer assertions above.
    expect(source.contains("'PASS'"),isTrue);
    expect(source.contains('ListView.separated('),isTrue);
    expect(source.contains("'HEX \${selectedHex!+1} SELECTED'"),isFalse);
  });

  test('gameplay HUD preserves unified hex hit architecture',(){
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
  });
}
