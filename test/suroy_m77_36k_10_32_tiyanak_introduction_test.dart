import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_tiyanak_introduction_progress.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_tiyanak_introduction.dart';

const _campaign = SuroyCampaignState(campaignId: 'suroy_story',
  currentChapterId: 'chapter_16', currentStoryNodeId: 'reached',
  activeCheckpointId: 'ch16.davao.tiyanak_boss', storyFlags: <String>{'reached.flag'});

Future<void> _open(WidgetTester tester, {
  int line = 0, required Future<void> Function(SuroyTiyanakIntroductionProgress) save,
}) async {
  await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) => Scaffold(
    body: TextButton(onPressed: () {
      showGeneralDialog<void>(context: context,
        pageBuilder: (context, animation, secondaryAnimation) => SuroyTiyanakIntroduction(
          progress: SuroyTiyanakIntroductionProgress(line: line),
          backgroundAsset: 'assets/courts/davao_region_court_16.png',
          portraitBuilder: (context, line) => const ColoredBox(color: Colors.brown),
          saveProgress: save));
    }, child: const Text('Open')),
  ))));
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  test('introduction cursor round-trips in the existing campaign without checkpoint change', () {
    expect(SuroyTiyanakIntroductionProgress.read(_campaign), isNull,
      reason: 'Historical boss saves must not acquire a new introduction.');
    for (var line = 0; line <= 4; line++) {
      final stamped = SuroyTiyanakIntroductionProgress(line: line).stamp(_campaign);
      const codec = SuroyPersistenceCodec();
      final restored = codec.decodeCampaign(codec.encodeCampaign(stamped));
      expect(SuroyTiyanakIntroductionProgress.read(restored)!.line, line);
      expect(restored.activeCheckpointId, _campaign.activeCheckpointId);
      expect(restored.currentStoryNodeId, _campaign.currentStoryNodeId);
      expect(restored.storyFlags, contains('reached.flag'));
      expect(SuroyTiyanakIntroductionProgress.read(restored)!.advance().line, line == 4 ? 4 : line + 1);
    }
  });

  test('malformed or ambiguous introductions fail closed', () {
    for (final flags in <Set<String>>[
      <String>{'ch16.tiyanak.introduction.v1.5'},
      <String>{'ch16.tiyanak.introduction.v2.0'},
      <String>{'ch16.tiyanak.introduction.v1.0', 'ch16.tiyanak.introduction.v1.1'},
    ]) {
      expect(() => SuroyTiyanakIntroductionProgress.read(_campaign.copyWith(storyFlags: flags)), throwsFormatException);
    }
  });

  test('VN references existing boy and exact supplied character assets', () {
    expect(SuroyTiyanakIntroduction.portraits, hasLength(4));
    for (final path in SuroyTiyanakIntroduction.portraits) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
    expect(SuroyTiyanakIntroduction.dialogue.first, isNot(contains('coin')));
    expect(SuroyTiyanakIntroduction.speakers, <String>['Nanai','Boy','Aswang','Tiyanak']);
  });

  testWidgets('failed write stays on Nanai, retry advances after save', (tester) async {
    var fail = true;
    final saved = <int>[];
    await _open(tester, save: (next) async {
      if (fail) throw StateError('Injected failure');
      saved.add(next.line);
    });
    await tester.tap(find.byKey(const Key('k32_intro_continue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('k32_save_error')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('k32_speaker'))).data, 'Nanai');
    expect(saved, isEmpty);
    fail = false;
    await tester.tap(find.byKey(const Key('k32_intro_continue')));
    await tester.pumpAndSettle();
    expect(saved, <int>[1]);
    expect(tester.widget<Text>(find.byKey(const Key('k32_speaker'))).data, 'Boy');
  });

  testWidgets('final Begin Battle waits for persistence and suppresses duplicate presses', (tester) async {
    final gate = Completer<void>();
    var writes = 0;
    await _open(tester, line: 3, save: (next) async {
      expect(next.complete, isTrue);
      writes++;
      await gate.future;
    });
    expect(find.text('BEGIN BATTLE'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const Key('k32_intro_continue')));
    button.onPressed!(); button.onPressed!();
    await tester.pump();
    expect(writes, 1);
    expect(find.byKey(const Key('k32_tiyanak_introduction')), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('k32_tiyanak_introduction')), findsNothing);
  });

  for (final size in <Size>[Size(360, 640), Size(740, 360), Size(1280, 720)]) {
    testWidgets('VN fits $size and remains manual', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      var writes = 0;
      await _open(tester, save: (next) async { writes++; });
      await tester.pump(const Duration(seconds: 5));
      expect(writes, 0);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('k32_intro_continue')), findsOneWidget);
    });
  }
}
