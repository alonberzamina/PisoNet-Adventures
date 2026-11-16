
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/kapre_animation_runtime.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M15.1 Kapre production states are complete', () {
    expect(
      KapreAnimationState.values,
      <KapreAnimationState>[
        KapreAnimationState.idle,
        KapreAnimationState.alert,
        KapreAnimationState.move,
        KapreAnimationState.attack1,
        KapreAnimationState.attack2,
        KapreAnimationState.hit,
        KapreAnimationState.summon,
        KapreAnimationState.defeat,
        KapreAnimationState.victory,
      ],
    );
  });

  test('M15.1 gameplay attack IDs map only to existing Kapre skills', () {
    expect(
      kapreAttackIdForState(KapreAnimationState.attack1),
      'kapre_heavy_strike',
    );
    expect(
      kapreAttackIdForState(KapreAnimationState.attack2),
      'kapre_smoke_burst',
    );
    expect(kapreAttackIdForState(KapreAnimationState.idle), isEmpty);
  });

  test('M15.1 base production states are Idle Alert Move only', () {
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.idle), isTrue);
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.alert), isTrue);
    expect(kapreUsesProductionBaseFrame(KapreAnimationState.move), isTrue);

    for (final state in <KapreAnimationState>[
      KapreAnimationState.attack1,
      KapreAnimationState.attack2,
      KapreAnimationState.hit,
      KapreAnimationState.summon,
      KapreAnimationState.defeat,
      KapreAnimationState.victory,
    ]) {
      expect(kapreUsesProductionBaseFrame(state), isFalse);
    }
  });

  test('M15.1 base pose resolver is deterministic', () {
    expect(kaprePoseName(KapreAnimationState.idle, .10), 'idle_1');
    expect(kaprePoseName(KapreAnimationState.idle, .50), 'idle_2');
    expect(kaprePoseName(KapreAnimationState.idle, .90), 'idle_3');
    expect(kaprePoseName(KapreAnimationState.alert, .50), 'alert');
    expect(kaprePoseName(KapreAnimationState.move, .10), 'move_1');
    expect(kaprePoseName(KapreAnimationState.move, .50), 'move_2');
    expect(kaprePoseName(KapreAnimationState.move, .90), 'move_3');
  });

  test('M15.1 base motion mirrors left and right owners', () {
    for (final state in <KapreAnimationState>[
      KapreAnimationState.idle,
      KapreAnimationState.alert,
      KapreAnimationState.move,
    ]) {
      final right = sampleKapreMotion(state, .44, facesRight: true);
      final left = sampleKapreMotion(state, .44, facesRight: false);
      expect(right.x, closeTo(-left.x, .0001));
      expect(right.rotation, closeTo(-left.rotation, .0001));
      expect(right.y, closeTo(left.y, .0001));
    }
  });

  test('M15.1 project gameplay profile still contains only Hampas and Usok', () {
    final source =
        File('lib/data/prototype_combat_profiles.dart').readAsStringSync();

    final kapreStart = source.indexOf("being: _being('kapre')");
    expect(kapreStart, greaterThanOrEqualTo(0));

    final nextProfile = source.indexOf('BeingCombatProfile(', kapreStart + 1);
    final block = source.substring(
      kapreStart,
      nextProfile > kapreStart ? nextProfile : source.length,
    );
    final normalized = compact(block);

    expect(normalized, contains("id:'kapre_heavy_strike'"));
    expect(normalized, contains("name:'Hampas'"));
    expect(normalized, contains("id:'kapre_smoke_burst'"));
    expect(normalized, contains("name:'Usok'"));
    expect(RegExp(r"id:'kapre_[^']+'").allMatches(normalized), hasLength(2));
  });

  test('M15.1 runtime foundation is consumed by M15.2 renderer', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(source, contains("import 'kapre_animation_runtime.dart';"));
    expect(normalized, contains("finalisKapre=widget.beingId=='kapre';"));
    expect(
      normalized,
      contains(
        'finalkapreProductionBaseActive='
        'isKapre&&kapreUsesProductionBaseFrame(kapreState);',
      ),
    );
    expect(source, contains('kapreFrameAsset'));
  });
}
