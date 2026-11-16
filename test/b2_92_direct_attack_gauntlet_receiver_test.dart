import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.92 direct attacks use responsive side gauntlet receivers',(){
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(src.contains("playerId:'player_a'"),isTrue);
    expect(src.contains("playerId:'player_b'"),isTrue);
    expect(src.contains("left:maya?layout.edgeOffset:null"),isTrue);
    expect(src.contains("right:maya?null:layout.edgeOffset"),isTrue);
    expect(src.contains('IgnorePointer('),isTrue);
    expect(src.contains('AnimatedSlide('),isTrue);
    expect(src.contains('AnimatedOpacity('),isTrue);
    expect(src.contains("assets/ui/gauntlets/tribal_woven.png"),isTrue);
    expect(src.contains("assets/ui/gauntlets/tribal_gilded.png"),isTrue);
    expect(src.contains("assets/ui/gauntlets/tribal_steel.png"),isTrue);
  });

  test('B2.92 gauntlet communicates target, integrity, and break impact',(){
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(src.contains('_shineController.repeat(reverse:true)'),isTrue);
    expect(src.contains('hearts:_mayaLife'),isTrue);
    expect(src.contains('hearts:_diegoLife'),isTrue);
    expect(src.contains('plateBreak:after<before'),isTrue);
    expect(src.contains('if(playerPrimary && heartLost)'),isTrue);
    expect(src.contains('if(playerPrimary)_finishGauntletAttackSession'),isFalse);
    expect(src.contains("Text('-1 ♥'"),isFalse);
  });

  test('B2.97.1 gauntlet remains through impact then exits slowly',(){
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final impact=src.split('void _finishGauntletAttackSession').last
        .split('void _finishDefendedGauntletSession').first;
    final receiver=src.split('class _DirectAttackGauntletReceiverState').last
        .split('class _TribalGauntletPainter').first;
    expect(impact.contains('plateBreak?850:520'),isTrue);
    expect(impact.contains('Duration(milliseconds:900)'),isFalse);
    expect(receiver.contains(':const Duration(milliseconds:1200)'),isTrue);
    expect(src.contains('final pulse=.38+.42*targetGlow;'),isFalse);
  });

  test('B2.97.2 defense reaction holds and resolves the gauntlet session',(){
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final guardian=src.split('void _resolveGuardianVeil').last
        .split('void _showSelectedCoinDetails').first;
    expect(src.contains("heldForAttack:_gauntletAttackSessionPlayerId=='player_a'"),isTrue);
    expect(src.contains("heldForAttack:_gauntletAttackSessionPlayerId=='player_b'"),isTrue);
    expect(src.contains('widget.heldForAttack || widget.impact'),isTrue);
    expect(guardian.contains('_finishDefendedGauntletSession(defendingPlayerId)'),isTrue);
    expect(guardian.contains('_finishGauntletAttackSession('),isTrue);
    expect(guardian.contains('plateBreak:mayaDamaged || diegoDamaged'),isTrue);
  });

  test('B2.97.2 gauntlet break uses visible rotating metallic fragments',(){
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(src.contains('clipBehavior:Clip.none'),isTrue);
    expect(src.contains('final fragments=<({Offset origin,Offset travel,double spin,double scale})>['),isTrue);
    expect(src.contains('canvas.rotate(fragment.spin)'),isTrue);
    expect(src.contains('shader=LinearGradient('),isTrue);
  });
}
