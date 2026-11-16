import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main(){
  test('AI difficulty and Hearts share the fixed-height player HUD row',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final aiBranch=source.indexOf('child:id==aiPlayerId');
    final humanBranch=source.indexOf(':Row(mainAxisSize:MainAxisSize.min',aiBranch);
    expect(aiBranch,greaterThanOrEqualTo(0));
    expect(humanBranch,greaterThan(aiBranch));
    final aiHud=source.substring(aiBranch,humanBranch);
    expect(aiHud.contains("ValueKey('dula-ai-player-hud-row')"),isTrue);
    expect(aiHud.contains('Column('),isFalse);
    expect(source.contains('if(heartText.isNotEmpty)Text(heartText'),isTrue);
    expect(source.contains(':heartsVisible'),isTrue);
    expect(source.contains("?'♥'*life"),isTrue);
    expect(aiHud.contains('if(heartText.isNotEmpty)Text(heartText'),isTrue);
    expect(aiHud.contains("'AI · \${aiDifficulty!.name.toUpperCase()}'"),isTrue);
  });
}
