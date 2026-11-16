
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_animation_runtime.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_sipa_presentation.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_ikot_ikot_presentation.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_hagis_sanga_presentation.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_hit_presentation.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_summon_presentation.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_defeat_presentation.dart';
import 'package:pisonet_adventures/features/dula/presentation/tikbalang_victory_presentation.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M14.11-R1 complete Tikbalang state model remains present', () {
    expect(
      TikbalangAnimationState.values,
      containsAll(<TikbalangAnimationState>[
        TikbalangAnimationState.idle,
        TikbalangAnimationState.alert,
        TikbalangAnimationState.move,
        TikbalangAnimationState.attack1,
        TikbalangAnimationState.attack2,
        TikbalangAnimationState.special,
        TikbalangAnimationState.hit,
        TikbalangAnimationState.summon,
        TikbalangAnimationState.defeat,
        TikbalangAnimationState.victory,
      ]),
    );
  });

  test('M14.11-R1 runtime gameplay profile locks all three attacks', () {
    final attacks = combatProfileFor('tikbalang').attacks;
    expect(attacks, hasLength(3));

    expect(
      (attacks[0].id, attacks[0].name, attacks[0].damage, attacks[0].range, attacks[0].area),
      ('tikbalang_wild_kick', 'Sipa', 28, AttackRange.melee, AreaPattern.single),
    );
    expect(
      (attacks[1].id, attacks[1].name, attacks[1].damage, attacks[1].range, attacks[1].area),
      ('tikbalang_lost_trail', 'Ikot-Ikot', 0, AttackRange.range1, AreaPattern.zone),
    );
    expect(
      (attacks[2].id, attacks[2].name, attacks[2].damage, attacks[2].range, attacks[2].area),
      ('tikbalang_branch_throw', 'Hagis-Sanga', 20, AttackRange.range2, AreaPattern.single),
    );
  });

  test('M14.11-R1 Hagis-Sanga description matches mechanics', () {
    final attack = combatProfileFor('tikbalang').attacks[2];
    expect(attack.description, contains('20 damage'));
    expect(attack.description, contains('Range 2'));
    expect(attack.description, contains('no forced movement'));
    expect(attack.description, isNot(contains('28 damage')));
    expect(attack.description, isNot(contains('Pushes')));
  });

  test('M14.11-R1 all production helpers remain active', () {
    expect(sampleTikbalangSipaPresentation(.48, facesRight: true).pose, isNotEmpty);
    expect(sampleTikbalangIkotIkotPresentation(.48, facesRight: true).pose, isNotEmpty);
    expect(sampleTikbalangHagisSangaPresentation(.48, facesRight: true).pose, isNotEmpty);
    expect(sampleTikbalangHitPresentation(.18, facesRight: true).pose, isNotEmpty);
    expect(sampleTikbalangSummonPresentation(.42, facesRight: true).pose, isNotEmpty);
    expect(sampleTikbalangDefeatPresentation(.60, facesRight: true).pose, isNotEmpty);
    expect(sampleTikbalangVictoryPresentation(.42, facesRight: true).pose, isNotEmpty);
  });

  test('M14.11-R1 renderer keeps dedicated Tikbalang routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains('finaltikbalangDedicatedRenderActive=isTikbalang;'));
    expect(normalized, contains("finaltikbalangFrameDirection=_facesRight?'right':'left';"));
    expect(normalized, contains('ValueKey<String>(tikbalangFrameAsset)'));
    expect(source, contains('tikbalangFallbackAsset'));

    for (final token in <String>[
      "widget.attackId=='tikbalang_wild_kick'",
      "widget.attackId=='tikbalang_lost_trail'",
      "widget.attackId=='tikbalang_branch_throw'",
      'sampleTikbalangSipaPresentation(',
      'sampleTikbalangIkotIkotPresentation(',
      'sampleTikbalangHagisSangaPresentation(',
      'sampleTikbalangHitPresentation(',
      'sampleTikbalangSummonPresentation(',
      'sampleTikbalangDefeatPresentation(',
      'sampleTikbalangVictoryPresentation(',
    ]) {
      expect(normalized, contains(compact(token)), reason: token);
    }
  });

  test('M14.11-R1 production atlas and pubspec remain complete', () {
    const root = 'assets/beings/tikbalang_production_atlas';
    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>[
        'alert', 'idle_1', 'idle_2', 'idle_3', 'move_1', 'move_2', 'move_3',
      ]) {
        expect(
          File('$root/tikbalang_${direction}_$pose.png').existsSync(),
          isTrue,
          reason: '$direction $pose',
        );
      }
    }
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('assets/beings/tikbalang_production_atlas/'),
    );
  });

  test('M14.11-R1 directional contracts remain mirrored', () {
    final right = sampleTikbalangMotion(
      TikbalangAnimationState.move,
      .46,
      facesRight: true,
    );
    final left = sampleTikbalangMotion(
      TikbalangAnimationState.move,
      .46,
      facesRight: false,
    );
    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.11-R1 protects Manananggal flicker contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(
      source,
      contains('gaplessPlayback:usesTiyanakFrames||isManananggal'),
    );
  });

  test('M14.11-R1 legacy Tikbalang base renderer does not return', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('sampleTikbalangBaseMotion(')));
    expect(source, isNot(contains('tikbalangBaseState')));
    expect(source, isNot(contains('tikbalangBaseProgress')));
  });
}
