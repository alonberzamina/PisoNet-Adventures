import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();

  test('B2.101.1 Nanai is fixed right with portrait behind and bubble above Battle Tray',(){
    expect(source,contains('class _NanaiPortrait'));
    expect(source,contains('class _NanaiMessageBubble'));
    expect(source,contains('MANGKUKUALAM · NANAI'));
    expect(source,contains('right:8'));
    expect(source.indexOf('child:_NanaiPortrait('),lessThan(source.indexOf('child:_CompactBottomHud(')));
    expect(source.indexOf('child:_NanaiMessageBubble('),greaterThan(source.indexOf('child:_CompactBottomHud(')));
    expect(source,contains('bottom:tutorialSnareRingOpen?null:14+68*coinScale+8'));
    expect(source,contains('top:tutorialSnareRingOpen?82:null'));
    expect(source,contains('_NanaiAuraPainter'));
  });

  test('B2.101 three Nanai roles use the approved portrait assets',(){
    expect(source,contains('assets/tutorial/nanai/balete_herbalist.png'));
    expect(source,contains('assets/tutorial/nanai/agimat_scholar.png'));
    expect(source,contains('assets/tutorial/nanai/night_ritualist.png'));
  });

  test('B2.101 ALN orbs carry the approved Baybayin identity',(){
    expect(source,contains("glyph:'ᜀ'"));
    expect(source,contains("const ['ᜀ','ᜎ','ᜎ','ᜀ','ᜈ᜔'][i]"));
    expect(source,contains('ALN is presented as five standalone elemental orbs'));
  });
}
