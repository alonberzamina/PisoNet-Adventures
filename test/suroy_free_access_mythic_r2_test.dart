import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/app/mythic_ui.dart';
import 'package:pisonet_adventures/app/pisonet_ui_architecture.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_free_battle_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_free_mode_entry.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_journey_resume_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_marker_encounter_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('debug Free access opens the production selector while Story stays locked', (tester) async {
    const values = <String, Object>{
      'pisonet.suroy.campaign.v1': 'untouched-locked-story',
      'pisonet.suroy.story_start.journal.v1': 'untouched-journal',
      'pisonet.suroy.tray.v1': 'untouched-tray',
      'pisonet.dula.sentinel': 'untouched-dula',
    };
    SharedPreferences.setMockInitialValues(values);
    const campaign = SuroyCampaignState(campaignId: 'book1',
      currentChapterId: 'chapter_1', currentStoryNodeId: 'start');
    bool? normalOpened;
    bool? debugOpened;
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(navigatorKey: navigator,
      theme: buildMythicTheme(),
      home: Builder(builder: (context) => Scaffold(body: Column(children: [
        TextButton(key: const Key('normal'), onPressed: () async {
          normalOpened = await openFreeSuroy(context, campaign: campaign);
        }, child: const Text('NORMAL')),
        TextButton(key: const Key('debug'), onPressed: () async {
          debugOpened = await openDebugFreeSuroy(context);
        }, child: const Text('DEBUG')),
      ])))));
    await tester.tap(find.byKey(const Key('normal')));
    await tester.pumpAndSettle();
    expect(normalOpened, isFalse);
    expect(find.byType(SuroyFreeBattleScreen), findsNothing);
    await tester.tap(find.byKey(const Key('debug')));
    await tester.pumpAndSettle();
    expect(find.byType(SuroyFreeBattleScreen), findsOneWidget);
    expect(find.byKey(const Key('free_battle_start_davao')), findsOneWidget);
    expect(find.byKey(const Key('free_battle_start_biringan')), findsOneWidget);
    expect(find.byKey(const Key('free_battle_start_siquijor')), findsOneWidget);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(debugOpened, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, values);
    expect(campaign.campaignCompleted, isFalse);
    expect(campaign.freeSuroyUnlocked, isFalse);
    expect(tester.takeException(), isNull);
  });

  test('debug bypass has a build guard and is exposed only in the debug hub section', () {
    final entry = File('lib/features/suroy/presentation/suroy_free_mode_entry.dart').readAsStringSync();
    final debug = entry.substring(entry.indexOf('Future<bool> openDebugFreeSuroy'));
    expect(debug, contains('if (!kDebugMode || !context.mounted) return false;'));
    expect(debug.indexOf('if (!kDebugMode'), lessThan(debug.indexOf('Navigator.push')));
    expect(debug, contains('const SuroyFreeBattleScreen()'));
    expect(debug, isNot(contains('repository.')));
    expect(debug, isNot(contains('saveCampaign')));
    final hub = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    final section = hub.substring(hub.indexOf("key: const Key('suroy_debug_free_entry')"));
    expect(section, contains("label: 'FREE SUROY TEST'"));
    expect(section, contains('openDebugFreeSuroy(context)'));
    expect(RegExp(r"if \(kDebugMode\) \.\.\.\[\s*PisonetOrnateButton\(\s*key: const Key\('suroy_debug_free_entry'\)")
      .hasMatch(hub), isTrue);
  });

  for (final width in <double>[360, 900]) {
    testWidgets('journey and encounter use shared Mythic chrome at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final screen in <Widget>[
        const SuroyJourneyResumeScreen(campaign: null,
          repository: SuroyPersistenceRepository(), journeyBuilder: null),
        const SuroyMarkerEncounterScreen(encounterId: 'test', title: 'SIQUIJOR'),
      ]) {
        await tester.pumpWidget(MaterialApp(theme: buildMythicTheme(), home: screen));
        await tester.pumpAndSettle();
        expect(find.byType(PisonetScreenScaffold), findsOneWidget);
        expect(find.byType(PisonetScreenHeader), findsOneWidget);
        expect(find.byType(OrnateFrame), findsWidgets);
        expect(find.byType(PisonetOrnateButton), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
