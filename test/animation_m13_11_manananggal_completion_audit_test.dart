import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const atlas = 'assets/beings/manananggal_production_atlas';

  test('M13.11 semantic production assets exist for both owners', () {
    const rightAssets = <String>[
      'manananggal_right_idle_1.png',
      'manananggal_right_idle_2.png',
      'manananggal_right_idle_3.png',
      'manananggal_right_alert.png',
      'manananggal_right_move_1.png',
      'manananggal_right_move_2.png',
      'manananggal_right_move_3.png',

      'manananggal_right_dagit_anticipation.png',
      'manananggal_right_dagit_lunge.png',
      'manananggal_right_dagit_impact.png',
      'manananggal_right_dagit_recovery.png',

      'manananggal_right_hagupit_anticipation.png',
      'manananggal_right_hagupit_sweep_start.png',
      'manananggal_right_hagupit_impact.png',
      'manananggal_right_hagupit_followthrough.png',
      'manananggal_right_hagupit_recovery.png',
      'manananggal_right_hagupit_reset.png',

      'manananggal_right_pagaspas_anticipation.png',
      'manananggal_right_pagaspas_upstroke.png',
      'manananggal_right_pagaspas_peak.png',
      'manananggal_right_pagaspas_downstroke.png',
      'manananggal_right_pagaspas_recovery.png',
      'manananggal_right_pagaspas_reset.png',

      'manananggal_right_hit_brace.png',
      'manananggal_right_hit_recoil.png',
      'manananggal_right_hit_heavy_recoil.png',
      'manananggal_right_hit_recover.png',

      'manananggal_right_summon_manifest.png',
      'manananggal_right_summon_emerge.png',
      'manananggal_right_summon_wing_open.png',
      'manananggal_right_summon_settle.png',

      'manananggal_right_defeat_stagger.png',
      'manananggal_right_defeat_fold.png',
      'manananggal_right_defeat_descend.png',
      'manananggal_right_defeat_defeated.png',

      'manananggal_right_victory_rise.png',
      'manananggal_right_victory_wing_spread.png',
      'manananggal_right_victory_triumph.png',
      'manananggal_right_victory_settle.png',
    ];

    const leftAssets = <String>[
      'manananggal_left_idle_1.png',
      'manananggal_left_idle_2.png',
      'manananggal_left_idle_3.png',
      'manananggal_left_alert.png',
      'manananggal_left_move_1.png',
      'manananggal_left_move_2.png',
      'manananggal_left_move_3.png',

      'manananggal_left_dagit_anticipation.png',
      'manananggal_left_dagit_lunge.png',
      'manananggal_left_dagit_impact.png',
      'manananggal_left_dagit_recovery.png',

      'manananggal_left_hagupit_anticipation.png',
      'manananggal_left_hagupit_sweep_start.png',
      'manananggal_left_hagupit_impact.png',
      'manananggal_left_hagupit_followthrough.png',
      'manananggal_left_hagupit_recovery.png',
      'manananggal_left_hagupit_reset.png',

      'manananggal_left_pagaspas_anticipation.png',
      'manananggal_left_pagaspas_upstroke.png',
      'manananggal_left_pagaspas_peak.png',
      'manananggal_left_pagaspas_downstroke.png',
      'manananggal_left_pagaspas_recovery.png',
      'manananggal_left_pagaspas_reset.png',

      'manananggal_left_hit_brace.png',
      'manananggal_left_hit_recoil.png',
      'manananggal_left_hit_heavy_recoil.png',
      'manananggal_left_hit_recover.png',

      'manananggal_left_summon_manifest.png',
      'manananggal_left_summon_emerge.png',
      'manananggal_left_summon_wing_open.png',
      'manananggal_left_summon_settle.png',

      'manananggal_left_defeat_stagger.png',
      'manananggal_left_defeat_fold.png',
      'manananggal_left_defeat_descend.png',
      'manananggal_left_defeat_defeated.png',

      'manananggal_left_victory_rise.png',
      'manananggal_left_victory_wing_spread.png',
      'manananggal_left_victory_triumph.png',
      'manananggal_left_victory_settle.png',
    ];

    for (final name in [...rightAssets, ...leftAssets]) {
      final file = File('$atlas/$name');
      expect(
        file.existsSync(),
        isTrue,
        reason: 'Missing production asset: $name',
      );
      expect(
        file.lengthSync(),
        greaterThan(1000),
        reason: 'Suspiciously small asset: $name',
      );
    }
  });

  test('renderer keeps directional production routing for Manananggal', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();

    expect(
      source,
      contains("final manananggalFrameDirection=_facesRight?'right':'left';"),
    );
    expect(
      source,
      contains(
        "'manananggal_\${manananggalFrameDirection}_\$manananggalUpperFrameName.png'",
      ),
    );
  });

  test('all semantic presentation helpers remain integrated', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();

    const helpers = <String>[
      'manananggalDagitPoseName(',
      'manananggalHagupitPoseName(',
      'manananggalPagaspasPoseName(',
      'manananggalHitPoseName(',
      'manananggalSummonPoseName(',
      'manananggalDefeatPoseName(',
      'sampleManananggalVictoryPresentation(',
    ];

    for (final helper in helpers) {
      expect(
        source,
        contains(helper),
        reason: 'Missing semantic helper: $helper',
      );
    }
  });

  test(
    'both-owner semantic routing is active for Summon Defeat and Victory',
    () {
      final source = File(
        'lib/features/dula/presentation/being_battle_art.dart',
      ).readAsStringSync();

      expect(
        source,
        isNot(contains("ManananggalAnimationState.summon=>_facesRight")),
      );
      expect(
        source,
        isNot(contains("ManananggalAnimationState.defeat=>_facesRight")),
      );
      expect(
        source,
        isNot(contains("ManananggalAnimationState.victory=>_facesRight")),
      );
    },
  );

  test('Move compatibility contract and flicker-free policy are locked', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();

    expect(source, contains('manananggalMovePoseKey'));
    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(
      source,
      contains('gaplessPlayback:usesTiyanakFrames||isManananggal'),
    );
  });

  test('legacy numbered attack filenames are not routed by renderer', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();

    const retired = <String>[
      "dagit_1",
      "dagit_2",
      "dagit_3",
      "hagupit_1",
      "hagupit_2",
      "hagupit_3",
      "pagaspas_1",
      "pagaspas_2",
      "pagaspas_3",
    ];

    for (final token in retired) {
      expect(
        source,
        isNot(contains(token)),
        reason: 'Legacy route remains: $token',
      );
    }
  });

  test('Manananggal animation support files exist', () {
    const files = <String>[
      'lib/features/dula/presentation/manananggal_animation_runtime.dart',
      'lib/features/dula/presentation/manananggal_dagit_presentation.dart',
      'lib/features/dula/presentation/manananggal_hagupit_presentation.dart',
      'lib/features/dula/presentation/manananggal_pagaspas_presentation.dart',
      'lib/features/dula/presentation/manananggal_hit_presentation.dart',
      'lib/features/dula/presentation/manananggal_summon_presentation.dart',
      'lib/features/dula/presentation/manananggal_defeat_presentation.dart',
      'lib/features/dula/presentation/manananggal_victory_presentation.dart',
    ];

    for (final path in files) {
      expect(
        File(path).existsSync(),
        isTrue,
        reason: 'Missing support file: $path',
      );
    }
  });
}
