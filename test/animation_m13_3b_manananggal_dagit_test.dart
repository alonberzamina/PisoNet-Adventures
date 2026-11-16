import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_animation_runtime.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_dagit_presentation.dart';

void main() {
  test('Dagit phase boundaries preserve the existing impact marker', () {
    expect(manananggalDagitPhaseAt(0), ManananggalDagitPhase.anticipation);
    expect(manananggalDagitPhaseAt(0.299), ManananggalDagitPhase.anticipation);
    expect(manananggalDagitPhaseAt(0.30), ManananggalDagitPhase.lunge);
    expect(manananggalDagitPhaseAt(0.579), ManananggalDagitPhase.lunge);
    expect(manananggalDagitPhaseAt(0.58), ManananggalDagitPhase.impact);
    expect(manananggalDagitPhaseAt(0.719), ManananggalDagitPhase.impact);
    expect(manananggalDagitPhaseAt(0.72), ManananggalDagitPhase.recovery);
    expect(manananggalDagitPhaseAt(1), ManananggalDagitPhase.recovery);
    final contract = manananggalAnimationContracts[ManananggalAnimationState.dagit]!;
    expect(contract.duration, const Duration(milliseconds: 900));
    expect(contract.impactProgress, manananggalDagitImpactProgress);
  });

  test('Dagit has no slash effect before the impact pose', () {
    for (final t in <double>[0, 0.15, 0.30, 0.50, 0.579]) {
      expect(manananggalDagitEffectOpacity(t), 0);
    }
    expect(manananggalDagitEffectOpacity(0.58), 0.92);
    expect(manananggalDagitEffectOpacity(0.88), 0);
    expect(manananggalDagitEffectOpacity(1), 0);
  });

  test('Dagit recoils before lunging and holds the impact position', () {
    final windup = sampleManananggalDagitMotion(0.25, facesRight: true);
    final impact = sampleManananggalDagitMotion(0.58, facesRight: true);
    final held = sampleManananggalDagitMotion(0.70, facesRight: true);
    final diego = sampleManananggalDagitMotion(0.58, facesRight: false);
    final end = sampleManananggalDagitMotion(1, facesRight: true);
    expect(windup.x, lessThan(0));
    expect(impact.x, closeTo(0.20, 0.000001));
    expect(held.x, impact.x);
    expect(diego.x, -impact.x);
    expect(end.x, closeTo(0, 0.000001));
    expect(end.y, closeTo(0, 0.000001));
  });

  test('lower body stays anchored and Reduce Motion stays still', () {
    for (final t in <double>[0, 0.2, 0.4, 0.58, 0.7, 0.85, 1]) {
      final lower = sampleManananggalMotion(ManananggalAnimationState.dagit,
          t, facesRight: true, bodyPart: 'lower');
      final reduced = sampleManananggalMotion(ManananggalAnimationState.dagit,
          t, facesRight: true, bodyPart: 'upper', reduceMotion: true);
      for (final motion in [lower, reduced]) {
        expect(motion.x, 0);
        expect(motion.y, 0);
        expect(motion.rotation, 0);
        expect(motion.scaleX, 1);
        expect(motion.scaleY, 1);
      }
    }
  });

  test('all eight real Dagit PNG assets must exist before installation', () {
    final unique = <String>{};
    for (final direction in [true, false]) {
      for (final t in <double>[0.1, 0.4, 0.6, 0.9]) {
        final path = manananggalDagitAsset(t, facesRight: direction);
        expect(unique.add(path), isTrue);
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Missing production pose: $path');
        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(26));
        expect(bytes.take(8).toList(), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
        final data = bytes.buffer.asByteData();
        expect(data.getUint32(16), 512, reason: path);
        expect(data.getUint32(20), 512, reason: path);
        expect(bytes[25], 6, reason: '$path must be RGBA');
      }
    }
    expect(unique.length, 8);
  });

  Widget figure(String owner, int pulse, {String body = 'upper', bool move = false}) {
    return MaterialApp(home: Scaffold(body: Center(child: BeingBattleFigure(
      beingId: 'manananggal', ownerId: owner, hp: 100, maxHp: 100,
      attackId: 'manananggal_talon_slash', attackPulse: pulse,
      movePulse: move ? 1 : 0, moveActive: move,
      manananggalBodyPart: body,
    ))));
  }

  bool hasImage(WidgetTester tester, String path) {
    return tester.widgetList<Image>(find.byType(Image)).any((image) {
      final provider = image.image;
      return provider is AssetImage && provider.assetName == path;
    });
  }

  for (final owner in ['player_a', 'player_b']) {
    testWidgets('Dagit renders all four new poses for $owner', (tester) async {
      await tester.pumpWidget(figure(owner, 0));
      await tester.pumpWidget(figure(owner, 1));
      // Establish the ticker's start, then visit each presentation interval.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(hasImage(tester, manananggalDagitAsset(0.1,
          facesRight: owner == 'player_a')), isTrue);
      await tester.pump(const Duration(milliseconds: 270));
      expect(hasImage(tester, manananggalDagitAsset(0.4,
          facesRight: owner == 'player_a')), isTrue);
      await tester.pump(const Duration(milliseconds: 180));
      expect(hasImage(tester, manananggalDagitAsset(0.6,
          facesRight: owner == 'player_a')), isTrue);
      await tester.pump(const Duration(milliseconds: 270));
      expect(hasImage(tester, manananggalDagitAsset(0.9,
          facesRight: owner == 'player_a')), isTrue);
      await tester.pump(const Duration(milliseconds: 110));
      for (final t in <double>[0.1, 0.4, 0.6, 0.9]) {
        expect(hasImage(tester, manananggalDagitAsset(t,
            facesRight: owner == 'player_a')), isFalse);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('lower body never selects upper Dagit pose files', (tester) async {
    await tester.pumpWidget(figure('player_a', 0, body: 'lower'));
    await tester.pumpWidget(figure('player_a', 1, body: 'lower'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 540));
    expect(hasImage(tester,
        'assets/beings/manananggal_production_atlas/manananggal_lower_idle_1.png'),
        isTrue);
    expect(hasImage(tester, manananggalDagitAsset(0.6, facesRight: true)), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
