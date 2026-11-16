import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_tiyanak_defeat_progress.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_tiyanak_defeat_cinematic.dart';

const _campaign = SuroyCampaignState(
  campaignId: 'suroy_story', currentChapterId: 'chapter_16',
  currentStoryNodeId: 'reached_node', activeCheckpointId: 'ch16.davao.tiyanak_boss',
  storyFlags: <String>{'reached.flag'},
);

Future<void> _open(WidgetTester tester, {
  int panel = 0,
  required Future<void> Function(SuroyTiyanakDefeatProgress) save,
}) async {
  await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) => Scaffold(
    body: TextButton(onPressed: () {
      showGeneralDialog<bool>(context: context,
        pageBuilder: (context, animation, secondaryAnimation) => SuroyTiyanakDefeatCinematic(
          progress: SuroyTiyanakDefeatProgress(panel: panel), saveProgress: save));
    }, child: const Text('Open')),
  ))));
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  test('all panel cursors survive the existing campaign codec without changing checkpoint', () {
    for (var panel = 0; panel <= 4; panel++) {
      final stamped = SuroyTiyanakDefeatProgress(panel: panel).stamp(_campaign);
      final codec = const SuroyPersistenceCodec();
      final restored = codec.decodeCampaign(codec.encodeCampaign(stamped));
      expect(SuroyTiyanakDefeatProgress.read(restored).panel, panel);
      expect(restored.activeCheckpointId, _campaign.activeCheckpointId);
      expect(restored.currentStoryNodeId, _campaign.currentStoryNodeId);
      expect(restored.storyFlags, contains('reached.flag'));
      expect(SuroyTiyanakDefeatProgress.read(stamped).advance().panel, panel == 4 ? 4 : panel + 1);
    }
  });

  test('missing progress starts once; invalid and ambiguous cursors fail closed', () {
    expect(SuroyTiyanakDefeatProgress.read(_campaign).panel, 0);
    for (final flags in <Set<String>>[
      <String>{'ch16.tiyanak.defeat_scene.v1.5'},
      <String>{'ch16.tiyanak.defeat_scene.v1.-1'},
      <String>{'ch16.tiyanak.defeat_scene.v2.0'},
      <String>{'ch16.tiyanak.defeat_scene.v1.0', 'ch16.tiyanak.defeat_scene.v1.1'},
    ]) {
      expect(() => SuroyTiyanakDefeatProgress.read(_campaign.copyWith(storyFlags: flags)), throwsFormatException);
    }
    final updated = const SuroyTiyanakDefeatProgress(panel: 2).stamp(
      const SuroyTiyanakDefeatProgress(panel: 1).stamp(_campaign));
    expect(updated.storyFlags.where((f) => f.startsWith(SuroyTiyanakDefeatProgress.prefix)), hasLength(1));
  });

  test('all four approved PNG assets are delivered', () {
    expect(SuroyTiyanakDefeatCinematic.assets, hasLength(4));
    for (final path in SuroyTiyanakDefeatCinematic.assets) {
      final bytes = File(path).readAsBytesSync();
      expect(bytes.take(8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
    }
  });

  testWidgets('failed save retains panel and retry advances exactly once', (tester) async {
    var fail = true;
    final saved = <int>[];
    await _open(tester, save: (progress) async {
      if (fail) throw StateError('Injected campaign write failure');
      saved.add(progress.panel);
    });
    await tester.tap(find.byKey(const Key('k30_scene_continue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('k30_save_error')), findsOneWidget);
    expect(find.byKey(const Key('k30_panel_0')), findsOneWidget);
    expect(saved, isEmpty);
    fail = false;
    await tester.tap(find.byKey(const Key('k30_scene_continue')));
    await tester.pumpAndSettle();
    expect(saved, <int>[1]);
    expect(find.byKey(const Key('k30_panel_1')), findsOneWidget);
    expect(find.byKey(const Key('k30_save_error')), findsNothing);
  });

  testWidgets('manual panels do not auto-advance and double input cannot duplicate a write', (tester) async {
    final gate = Completer<void>();
    var calls = 0;
    await _open(tester, save: (progress) async { calls++; await gate.future; });
    await tester.pump(const Duration(seconds: 10));
    expect(calls, 0);
    expect(find.byKey(const Key('k30_panel_0')), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const Key('k30_scene_continue')));
    button.onPressed!();
    button.onPressed!();
    await tester.pump();
    expect(calls, 1);
    expect(tester.widget<FilledButton>(find.byKey(const Key('k30_scene_continue'))).onPressed, isNull);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('k30_panel_1')), findsOneWidget);
  });

  testWidgets('last acknowledgement saves completion before fading and closing', (tester) async {
    final saved = <int>[];
    await _open(tester, panel: 3, save: (progress) async { saved.add(progress.panel); });
    await tester.tap(find.byKey(const Key('k30_scene_continue')));
    await tester.pump();
    expect(saved, <int>[4]);
    expect(tester.widget<AnimatedOpacity>(find.byKey(const Key('k30_blackout'))).opacity, 1);
    expect(find.byKey(const Key('k30_scene_continue')), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('k30_tiyanak_cinematic')), findsNothing);
  });
}
