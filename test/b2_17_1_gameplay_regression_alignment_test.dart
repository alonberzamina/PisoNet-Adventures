import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('legacy tests do not require deleted development subtitle',(){
    for(final entity in Directory('test').listSync()){
      if(entity is! File || !entity.path.endsWith('.dart'))continue;
      if(entity.path.endsWith('b2_17_1_gameplay_regression_alignment_test.dart'))continue;

      final source=entity.readAsStringSync();
      expect(
        RegExp(
          r"find\.text\('VILLAGE → FOREST → CLEARING → COAST → WATER'\)",
        ).hasMatch(source),
        isFalse,
        reason:'${entity.path} still depends on deleted development subtitle',
      );
    }
  });

  test('gameplay wiring and unified hit architecture remain intact',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('if(_paused)return;'),isTrue);
    // Normal Court mode is still selection-only.
    expect(source.contains('if(_summonBeingId==null){'),isTrue);
    expect(source.contains('setState(()=>selectedHex=globalHex);'),isTrue);
    // Summon Placement is the explicit exception: legal Home hex -> select -> confirm.
    expect(source.contains('if(!_isLegalSummonHex(globalHex)){'),isTrue);
    expect(source.contains('_pendingSummonHex=globalHex;'),isTrue);
    expect(source.contains('_confirmSummon(globalHex);'),isTrue);
    expect(source.contains('_mayaTurn=!_mayaTurn;'),isTrue);
    expect(source.contains('_actions=3;'),isTrue);
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
  });
}
