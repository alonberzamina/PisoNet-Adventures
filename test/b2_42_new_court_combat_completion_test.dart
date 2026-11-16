import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/professional_being_animation_runtime.dart';

void main(){
  test('B2.42 combat completion contract is wired',(){
    final src=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final art=File('lib/features/dula/presentation/being_battle_art.dart').readAsStringSync();
    expect(
      ProfessionalBeingAnimationRuntime.profileFor('duwende')
          .occupiedHexScale,
      .60,
    );
    expect(
      src.contains(
        'ProfessionalBeingAnimationRuntime.profileFor(id).occupiedHexScale',
      ),
      isTrue,
    );
    expect(src.contains('_floatingDamageByInstance'),isTrue);
    expect(src.contains('canSelectedAttackTargetPlayer'),isTrue);
    expect(src.contains('Icons.shield'),isTrue);
    expect(src.contains("onPlayerTarget:_resolveAttackOnPlayer"),isTrue);
    expect(art.contains('defeated'),isTrue);
    expect(art.contains('_defeatController'),isTrue);
  });
}
