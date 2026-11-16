import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_sirena_introduction_progress.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_sirena_warning_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> tick(WidgetTester tester, [int frames = 20]) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('K59 warning overlay preserves exact authored Court polygons',
      (tester) async {
    const areas = <List<int>>[
      <int>[0],
      <int>[2],
    ];
    const geometry = SuroyPixelCourtOverlayGeometry(
      centers: <Offset>[
        Offset(30, 30),
        Offset(90, 30),
        Offset(150, 30),
      ],
      radii: <double>[24, 24, 24],
      polygons: <List<Offset>>[
        <Offset>[
          Offset(30, 4),
          Offset(54, 17),
          Offset(54, 43),
          Offset(30, 56),
          Offset(6, 43),
          Offset(6, 17),
        ],
        <Offset>[
          Offset(90, 4),
          Offset(114, 17),
          Offset(114, 43),
          Offset(90, 56),
          Offset(66, 43),
          Offset(66, 17),
        ],
        <Offset>[
          Offset(150, 4),
          Offset(174, 17),
          Offset(174, 43),
          Offset(150, 56),
          Offset(126, 43),
          Offset(126, 17),
        ],
      ],
    );

    await tester.pumpWidget(const MaterialApp(
      home: SizedBox.expand(
        child: SuroySirenaWarningOverlay(
          geometry: geometry,
          areas: areas,
          reduceMotion: true,
        ),
      ),
    ));

    expect(find.byKey(const Key('sirena_warning_hex_overlay')), findsOneWidget);
    final overlay = tester.widget<SuroySirenaWarningOverlay>(
      find.byType(SuroySirenaWarningOverlay),
    );
    expect(overlay.areas, same(areas));
    expect(overlay.geometry.polygons, same(geometry.polygons));
    expect(overlay.reduceMotion, isTrue);
    expect(find.byType(IgnorePointer), findsWidgets);
  });

  testWidgets('K59 live Song warns exact hexes until Surge resolves',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sentinel': 'keep',
    });

    await tester.pumpWidget(const MaterialApp(
      home: SuroyAdventureHexMapScreen(
        mapId: 'siquijor',
        storyFacing: true,
        qaPreset: SuroyEndgameQaPreset.canonicalPhase,
        qaCanonicalPhase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    ));
    await tick(tester, 100);

    expect(find.byType(SuroySirenaWarningOverlay), findsNothing);
    for (var line = 0;
        line < SuroySirenaIntroductionProgress.lineCount;
        line++) {
      await tester.tap(find.byKey(const Key('k10581_face_sirena')));
      await tick(tester, 12);
    }
    await tick(tester, 24);

    tester
        .widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud))
        .onPass!();
    await tick(tester, 24);

    expect(find.byKey(const Key('sirena_warning_hex_overlay')), findsOneWidget);
    final warning = tester.widget<SuroySirenaWarningOverlay>(
      find.byType(SuroySirenaWarningOverlay),
    );
    expect(warning.areas, hasLength(1));
    expect(warning.areas.single, hasLength(3));
    expect(warning.areas.single.toSet(), hasLength(3));
    expect(
      warning.areas.single.every(
        (hex) => warning.areas.single.any(
          (other) => other != hex &&
              SuroyHexRules.adjacentHexes(hex).contains(other),
        ),
      ),
      isTrue,
    );
    final exactWarning = warning.areas
        .map((area) => List<int>.from(area))
        .toList(growable: false);

    await tick(tester, 12);
    expect(
      tester
          .widget<SuroySirenaWarningOverlay>(
            find.byType(SuroySirenaWarningOverlay),
          )
          .areas,
      exactWarning,
    );

    tester
        .widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud))
        .onPass!();
    await tick(tester, 40);
    expect(find.byType(SuroySirenaWarningOverlay), findsNothing);
    expect((await SharedPreferences.getInstance()).getKeys(), <String>{'sentinel'});
  });
}
