import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('top HUD anchors dynamic player panels and centers match state',(){
    expect(source.contains('alignment:Alignment.centerLeft'),isTrue);
    expect(source.contains("_playerPanel('MAYA','player_a'"),isTrue);
    expect(source.contains('mainAxisAlignment:MainAxisAlignment.center'),isTrue);
    expect(source.contains("_playerPanel('DIEGO','player_b'"),isTrue);
    expect(source.contains(r"_chip('${seconds~/60}:${(seconds%60).toString().padLeft(2,'0')}')"),isTrue);
    expect(source.contains("paused?'▶':'Ⅱ'"),isTrue);
  });

  test('Court keeps unified hit architecture',(){
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
  });

  test('normal hex selection remains selection-only',(){
    expect(source.contains('if(_summonBeingId==null){'),isTrue);
    expect(source.contains('setState(()=>selectedHex=globalHex);'),isTrue);
    expect(source.contains('_actions-=1;'),isFalse);
  });

  test('Summon Placement is an explicit Home-zone interaction state',(){
    expect(source.contains('globalHex~/6!=_currentHomeZone'),isTrue);
    expect(source.contains('_pendingSummonHex=globalHex;'),isTrue);
    expect(source.contains('_confirmSummon(globalHex);'),isTrue);
  });
}
