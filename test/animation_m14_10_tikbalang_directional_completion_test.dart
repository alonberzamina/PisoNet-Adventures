import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
  test('M14.10 base Idle Alert Move mirror horizontal motion', () {
    for (final state in <TikbalangAnimationState>[
      TikbalangAnimationState.idle,
      TikbalangAnimationState.alert,
      TikbalangAnimationState.move,
    ]) {
      final right = sampleTikbalangMotion(
        state,
        .46,
        facesRight: true,
      );
      final left = sampleTikbalangMotion(
        state,
        .46,
        facesRight: false,
      );

      expect(
        right.x,
        closeTo(-left.x, .0001),
        reason: '$state x must mirror',
      );
      expect(
        right.rotation,
        closeTo(-left.rotation, .0001),
        reason: '$state rotation must mirror',
      );
      expect(
        right.y,
        closeTo(left.y, .0001),
        reason: '$state y must remain equivalent',
      );
    }
  });

  test('M14.10 Sipa mirrors both owners', () {
    final right = sampleTikbalangSipaPresentation(.48, facesRight: true);
    final left = sampleTikbalangSipaPresentation(.48, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
    expect(right.y, closeTo(left.y, .0001));
  });

  test('M14.10 Ikot-Ikot mirrors both owners', () {
    final right =
        sampleTikbalangIkotIkotPresentation(.48, facesRight: true);
    final left =
        sampleTikbalangIkotIkotPresentation(.48, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
    expect(right.effectSpin, closeTo(-left.effectSpin, .0001));
  });

  test('M14.10 Hagis-Sanga mirrors both owners', () {
    final right =
        sampleTikbalangHagisSangaPresentation(.32, facesRight: true);
    final left =
        sampleTikbalangHagisSangaPresentation(.32, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.10 Hit mirrors both owners', () {
    final right = sampleTikbalangHitPresentation(.18, facesRight: true);
    final left = sampleTikbalangHitPresentation(.18, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.10 Summon mirrors both owners', () {
    final right =
        sampleTikbalangSummonPresentation(.40, facesRight: true);
    final left =
        sampleTikbalangSummonPresentation(.40, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.10 Defeat mirrors both owners', () {
    final right =
        sampleTikbalangDefeatPresentation(.60, facesRight: true);
    final left =
        sampleTikbalangDefeatPresentation(.60, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.10 Victory mirrors both owners', () {
    final right =
        sampleTikbalangVictoryPresentation(.42, facesRight: true);
    final left =
        sampleTikbalangVictoryPresentation(.42, facesRight: false);

    expect(right.x, closeTo(-left.x, .0001));
    expect(right.rotation, closeTo(-left.rotation, .0001));
  });

  test('M14.10 renderer keeps directional atlas ownership contract', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(
      normalized,
      contains("finaltikbalangFrameDirection=_facesRight?'right':'left';"),
    );
    expect(
      normalized,
      contains(
        "'tikbalang_\${tikbalangFrameDirection}_\$tikbalangFrameName.png'",
      ),
    );
    expect(
      normalized,
      contains('facesRight:_facesRight'),
    );
  });

  test('M14.10 production atlas still contains both directions', () {
    const root = 'assets/beings/tikbalang_production_atlas';

    for (final direction in <String>['right', 'left']) {
      for (final pose in <String>[
        'alert',
        'idle_1',
        'idle_2',
        'idle_3',
        'move_1',
        'move_2',
        'move_3',
      ]) {
        expect(
          File('$root/tikbalang_${direction}_$pose.png').existsSync(),
          isTrue,
          reason: 'Missing $direction $pose Tikbalang production frame',
        );
      }
    }
  });

  test('M14.10 keeps all three Tikbalang gameplay attacks', () {
    final source = File(
      'lib/data/prototype_combat_profiles.dart',
    ).readAsStringSync();
    final normalized = compact(source);

    expect(normalized, contains("id:'tikbalang_wild_kick'"));
    expect(normalized, contains("id:'tikbalang_lost_trail'"));
    expect(normalized, contains("id:'tikbalang_branch_throw'"));
  });
}
