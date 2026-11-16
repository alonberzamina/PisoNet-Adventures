import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle_runtime.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry, SuroyPixelCourtBossActionRing;
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_holy_rain_attack.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_court_art.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kaptan_tribute_arrival.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_gaba_bakunawa_court_art.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_kapre_defeat_court_cinematic.dart'
    show SuroyGabaWaterBlastEffect, SuroyKapreImpactPresentation;

void main() {
  const runtime = SuroyBakunawaFinalBattleRuntime();

  test('Holy Rain clears arriving waves while the finishing sequence stays open', () {
    var state = runtime.begin(runtime.create());
    expect(state.holyRainReady, isTrue);
    final original = <String, int>{
      for (final unit in state.activeUnits) unit.id: unit.hex,
    };
    expect(original.length, 7);
    expect(original, <String, int>{
      for (final unit in SuroyBakunawaFinalBattleRuntime.revealedArmy)
        unit.id: unit.hex,
    });
    expect(original.values.every((hex) =>
        hex != state.kaptanHex &&
        !SuroyCourt3x10Foundation.adjacentHexes(state.kaptanHex)
            .contains(hex)), isTrue);
    state = runtime.castHolyRain(state);
    expect(state.defeatedUnitIds, original.keys.toSet());
    expect(state.battle.holyRainCasts, 1);
    expect(state.activeUnits, isEmpty);
    expect({for (final unit in state.units) unit.id: unit.hex}, original);
    expect(runtime.castHolyRain(state), same(state));
    state = runtime.fullWaterBlast(state);
    expect(state.bakunawaAttackPulse, 1);
    expect(state.activeUnits.map((unit) => unit.id),
        SuroyBakunawaFinalBattleRuntime.secondWave.map((unit) => unit.id));
    expect(state.activeUnits.every((unit) => unit.hex != state.kaptanHex &&
        !SuroyCourt3x10Foundation.adjacentHexes(state.kaptanHex)
            .contains(unit.hex)), isTrue);
    state = runtime.castHolyRain(state);
    expect(state.bakunawaFullyManifested, isTrue);
    expect(state.activeUnits, isEmpty);
    expect(state.defeatedUnitIds, <String>{
      ...original.keys,
      for (final unit in SuroyBakunawaFinalBattleRuntime.secondWave) unit.id,
    });
    state = runtime.fullWaterBlast(state);
    expect(state.battle.kaptanGuard, 1);
    expect(state.activeUnits, isEmpty);
    expect(state.holyRainReady, isTrue);
    state = runtime.castHolyRain(state);
    expect(state.activeUnits.map((unit) => unit.id),
        SuroyBakunawaFinalBattleRuntime.thirdWave.map((unit) => unit.id));
    expect(state.battle.holyRainCasts, 2);
    state = runtime.castHolyRain(state);
    expect(state.activeUnits, isEmpty);
    expect(state.holyRainStrikeCount, 4);
    state = runtime.kidlatSuntok(state, unitId: 'gaba_bakunawa',
        visibleHexes: const <int>{26});
    expect(state.battle.phase, SuroyBakunawaBattlePhase.victory);
    expect(state.kaptanHex, 26);
  });

  test('Kidlat first and Kidlat between rains reset the sequence', () {
    var state = runtime.begin(runtime.create());
    expect(state.canKidlatBakunawa, isTrue);
    state = runtime.kidlatSuntok(state, unitId: 'gaba_bakunawa',
        visibleHexes: const <int>{26});
    expect(state.kidlatStrikeCount, 1);
    expect(state.battle.phase, SuroyBakunawaBattlePhase.holyRainOneReady);
    expect(state.kaptanHex, 1);
    expect(state.battle.kaptanGuard, 3);
    state = runtime.castHolyRain(state);
    state = runtime.fullWaterBlast(state);
    state = runtime.kidlatSuntok(state, unitId: 'gaba_bakunawa',
        visibleHexes: const <int>{26});
    expect(state.kidlatStrikeCount, 2);
    expect(state.battle.holyRainCasts, 0);
    expect(state.battle.phase, SuroyBakunawaBattlePhase.holyRainOneReady);
    state = runtime.castHolyRain(state);
    expect(state.battle.holyRainCasts, 1);
    expect(state.pendingBakunawaTurn, isTrue);
  });

  test('Kaptan can make consecutive legal Court moves in one round', () {
    var state = runtime.begin(runtime.create());
    final edge = runtime.moveKaptan(state, 0);
    expect(edge.kaptanHex, 0);
    expect(runtime.moveKaptan(edge, 1).kaptanHex, 1);
    expect(runtime.moveKaptan(edge, -1), same(edge));
    expect(runtime.moveKaptan(edge, 0), same(edge));
    expect(runtime.moveKaptan(edge, 28).kaptanHex, 28);
    expect(runtime.moveKaptan(edge, 29), same(edge)); // GABA-occupied.
    final moved = runtime.moveKaptan(state, 3);
    expect(moved.kaptanHex, 3);
    final secondMove = runtime.moveKaptan(moved, 6);
    expect(secondMove.kaptanHex, 6);
    expect(secondMove.battle.round, moved.battle.round);
    expect(runtime.moveKaptan(secondMove, 3).kaptanHex, 3);
    expect(runtime.moveKaptan(secondMove, 26), same(secondMove));
    state = runtime.castHolyRain(secondMove);
    state = runtime.fullWaterBlast(state);
    expect(state.battle.round, 2);
    expect(runtime.moveKaptan(state, 3).kaptanHex, 3);
  });

  testWidgets('Court effects use separate attack poses and target geometry',
      (tester) async {
    const geometry = SuroyPixelCourtOverlayGeometry(
      centers: <Offset>[Offset(40, 220), Offset(90, 200), Offset(160, 150)],
      radii: <double>[20, 20, 20],
      polygons: <List<Offset>>[<Offset>[], <Offset>[], <Offset>[]],
    );
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Stack(
      children: <Widget>[
        SuroyKaptanHolyRainAttack(geometry: geometry, castNumber: 1),
      ],
    ))));
    expect(find.byKey(const Key('ch19_kaptan_holy_rain_impact')),
        findsOneWidget);
    expect(tester.widget<SuroyKaptanCourtArt>(
      find.byType(SuroyKaptanCourtArt)).state,
        SuroyKaptanPresentationState.holyRainAttack);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(
      children: <Widget>[
        SuroyKaptanHolyRainAttack(
          geometry: geometry, castNumber: 1, kaptanHex: 2),
      ],
    ))));
    expect(tester.widget<SuroyKaptanTributeCourtArrival>(
      find.byType(SuroyKaptanTributeCourtArrival)).hex, 2);
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Stack(
      children: <Widget>[
        SuroyKaptanKidlatSuntokAttack(geometry: geometry, targetHex: 2),
      ],
    ))));
    expect(find.byKey(const Key('ch19_kaptan_kidlat_suntok_impact')),
        findsOneWidget);
    expect(tester.widget<SuroyKaptanCourtArt>(
      find.byType(SuroyKaptanCourtArt)).state,
        SuroyKaptanPresentationState.kidlatSuntokAttack);
    expect(tester.widget<SuroyKaptanTributeCourtArrival>(
        find.byType(SuroyKaptanTributeCourtArrival)).centerOverride,
        geometry.centers[1]);
    await tester.pump(const Duration(milliseconds: 650));
    final moving = tester.widget<SuroyKaptanTributeCourtArrival>(
        find.byType(SuroyKaptanTributeCourtArrival));
    expect(moving.centerOverride!.dx, greaterThan(geometry.centers[1].dx));
    expect(moving.centerOverride!.dx, lessThan(geometry.centers[2].dx));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<SuroyKaptanTributeCourtArrival>(
        find.byType(SuroyKaptanTributeCourtArrival)).centerOverride,
        geometry.centers[2]);
  });

  testWidgets('an early Kidlat lunges toward Bakunawa and recoils',
      (tester) async {
    const geometry = SuroyPixelCourtOverlayGeometry(
      centers: <Offset>[Offset(40, 220), Offset(90, 200), Offset(160, 150)],
      radii: <double>[20, 20, 20],
      polygons: <List<Offset>>[<Offset>[], <Offset>[], <Offset>[]],
    );
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Stack(
      children: <Widget>[
        SuroyKaptanKidlatSuntokAttack(
            geometry: geometry, targetHex: 2, returnToStart: true),
      ],
    ))));
    await tester.pump(const Duration(milliseconds: 600));
    final lunge = tester.widget<SuroyKaptanTributeCourtArrival>(
        find.byType(SuroyKaptanTributeCourtArrival)).centerOverride!;
    expect(lunge.dx, greaterThan(geometry.centers[1].dx));
    expect(lunge.dx, lessThanOrEqualTo(geometry.centers[2].dx));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<SuroyKaptanTributeCourtArrival>(
        find.byType(SuroyKaptanTributeCourtArrival)).centerOverride,
        geometry.centers[1]);
  });

  testWidgets('Bakunawa reuses the Kapre water blast from its staged mouth',
      (tester) async {
    final geometry = SuroyPixelCourtOverlayGeometry(
      centers: List<Offset>.generate(30, (i) => Offset(30.0 + i * 6, 130)),
      radii: List<double>.filled(30, 16),
      polygons: List<List<Offset>>.generate(30, (_) => <Offset>[]),
    );
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Stack(
      children: <Widget>[
        SuroyBakunawaFullWaterBlast(geometry: geometry, kaptanHex: 1),
      ],
    ))));
    expect(find.byKey(const Key('ch19_bakunawa_full_water_blast')),
        findsOneWidget);
    expect(SuroyBakunawaFullWaterBlast.duration,
        SuroyKapreImpactPresentation.duration);
    final blast = tester.widget<SuroyGabaWaterBlastEffect>(
        find.byType(SuroyGabaWaterBlastEffect));
    expect(blast.source, SuroyGabaBakunawaVisualIdentity.mouthOnCourt(
        tester.getSize(find.byKey(
            const Key('ch19_bakunawa_full_water_blast')))));
    expect(blast.source, isNot(geometry.centers[26]));
    expect(blast.center, geometry.centers[1]);
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(SuroyGabaWaterBlastEffect), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Kaptan uses the existing Being action and attack-choice rings',
      (tester) async {
    const rain = BeingAttack(id: 'kaptan_holy_rain', name: 'Holy Rain',
      range: AttackRange.range2, area: AreaPattern.zoneAndAdjacent,
      effectType: AttackEffectType.damage, damage: 1,
      description: 'ALL GABA · AOE');
    var chosen = false;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SizedBox(
      width: 238, height: 139,
      child: SuroyPixelCourtBossActionRing(
        choosingAttack: false, attacks: const <BeingAttack>[rain],
        onMove: () {}, canMove: true,
        onAttack: () {}, onChoose: (_) {}, onDetails: () {}, onClose: () {},
      ),
    ))));
    expect(find.text('ATTACK'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SizedBox(
      width: 238, height: 139,
      child: SuroyPixelCourtBossActionRing(
        choosingAttack: true, attacks: const <BeingAttack>[rain],
        onMove: () {}, canMove: true,
        onAttack: () {}, onChoose: (_) => chosen = true,
        onDetails: () {}, onClose: () {},
      ),
    ))));
    expect(find.textContaining('HOLY RAIN'), findsOneWidget);
    await tester.tap(find.textContaining('HOLY RAIN'));
    expect(chosen, isTrue);
  });
}
