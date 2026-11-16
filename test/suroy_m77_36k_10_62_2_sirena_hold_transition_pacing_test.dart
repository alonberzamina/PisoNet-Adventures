import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_sirena_court_introduction.dart';

Widget harness(
  SuroySirenaHoldTransitionStage stage, {
  bool reduceMotion = false,
}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: SizedBox.expand(
          child: SuroySirenaHoldCompletionTransition(stage: stage),
        ),
      ),
    );

void main() {
  test('K.10.62.2 authored transition provides four seconds of breathing room', () {
    expect(
      SuroySirenaHoldTransitionTiming.settle +
          SuroySirenaHoldTransitionTiming.completion +
          SuroySirenaHoldTransitionTiming.letterbox +
          SuroySirenaHoldTransitionTiming.quiet,
      SuroySirenaHoldTransitionTiming.total,
    );
    expect(SuroySirenaHoldTransitionTiming.total.inMilliseconds, 4000);
  });

  testWidgets('K.10.62.2 completion banner precedes the cinematic bars',
      (tester) async {
    await tester.pumpWidget(
      harness(SuroySirenaHoldTransitionStage.settling),
    );
    expect(find.byKey(const Key('k10622_sirena_hold_transition')), findsOneWidget);
    expect(find.byKey(const Key('k10622_sirena_hold_input_gate')), findsOneWidget);
    expect(find.byKey(const Key('k10622_hold_complete_banner')), findsNothing);
    expect(find.byKey(const Key('k10622_sirena_transition_top_bar')), findsNothing);

    await tester.pumpWidget(
      harness(SuroySirenaHoldTransitionStage.completion),
    );
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('HOLD THE GROUND'), findsOneWidget);
    expect(find.text('COMPLETE'), findsOneWidget);
    expect(find.byKey(const Key('k10622_sirena_transition_top_bar')), findsNothing);

    await tester.pumpWidget(
      harness(SuroySirenaHoldTransitionStage.letterbox),
    );
    expect(find.byKey(const Key('k10622_hold_complete_banner')), findsNothing);
    expect(find.byKey(const Key('k10622_sirena_transition_top_bar')), findsOneWidget);
    await tester.pump(SuroySirenaHoldTransitionTiming.letterbox);
    expect(
      tester.getSize(find.byKey(const Key('k10622_sirena_transition_top_bar'))).height,
      greaterThan(50),
    );
    expect(
      tester.getSize(find.byKey(const Key('k10622_sirena_transition_bottom_bar'))).height,
      greaterThan(50),
    );
  });

  testWidgets('K.10.62.2 Reduce Motion keeps a readable static handoff',
      (tester) async {
    await tester.pumpWidget(
      harness(
        SuroySirenaHoldTransitionStage.letterbox,
        reduceMotion: true,
      ),
    );
    await tester.pump();
    expect(
      tester.getSize(find.byKey(const Key('k10622_sirena_transition_top_bar'))).height,
      greaterThan(50),
    );
  });

  test('K.10.62.2 live boundary saves before pacing and resumes at dialogue', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final start = source.indexOf('Future<bool> _tryEnterSiquijorSirena()');
    final end = source.indexOf('// M77.36K.10.59', start);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final boundary = source.substring(start, end);

    final capture = boundary.indexOf('_captureCanonicalDavaoRuntime(');
    final campaignSave = boundary.indexOf('saveCampaign(nextCampaign)');
    final presentation =
        boundary.indexOf('await _playSirenaHoldCompletionTransition()');
    expect(capture, isNonNegative);
    expect(campaignSave, greaterThan(capture));
    expect(presentation, greaterThan(campaignSave));
    expect(boundary, contains('_sirenaHoldTransitionActive = true'));
    expect(boundary, contains('_sirenaHoldTransitionActive = false'));

    final openStart = source.indexOf('void _openSirenaIntroduction()');
    final openEnd = source.indexOf(
      'void _activateSirenaIntroduction()',
      openStart,
    );
    final directResume = source.substring(openStart, openEnd);
    expect(directResume, contains('setState(_activateSirenaIntroduction)'));
    expect(directResume, isNot(contains('_playSirenaHoldCompletionTransition')));
  });

  test('K.10.62.2 bridge hides Sirena and blocks every Court command', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('(_sirenaHoldTransitionActive || _sirenaIntroductionActive)'),
    );
    expect(source, contains('!_sirenaHoldTransitionActive &&'));
    expect(source, contains('_sirenaHoldTransitionHidesChrome ||'));
    expect(source, contains('SuroySirenaHoldCompletionTransition('));
    expect(source, contains('absorbing:\n                    _manananggalPanActive || _sirenaHoldTransitionActive ||'));
  });
}
