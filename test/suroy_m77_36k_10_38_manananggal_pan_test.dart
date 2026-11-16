import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

Future<void> _show(WidgetTester tester, {int request = 0, int restore = 0, bool reduced = false,
    required VoidCallback complete}) async {
  await tester.pumpWidget(MaterialApp(home: MediaQuery(
    data: MediaQueryData(size: const Size(600, 400), disableAnimations: reduced),
    child: Scaffold(body: SuroyPixelCourt(
      mapAsset: 'assets/courts/biringan_court_17.png',
      beings: const <SuroyPixelCourtVisualBeing>[],
      introductionPanRequest: request, introductionPanRestoreRequest: restore, onIntroductionPanComplete: complete,
      controls: SuroyPixelCourtControls(cameraLocked: true, showHexBorders: false,
        showHexNumbers: false, paused: false, round: 1, mayaTurn: true,
        actionsRemaining: 5, showFogOfWar: false, onFeedback: (_) {}),
    )),
  )));
}
InteractiveViewer _viewer(WidgetTester tester) => tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
double _x(WidgetTester tester) => _viewer(tester).transformationController!.value.entry(0, 3);
Future<void> _size(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  expect(tester.takeException(), isNull);
}
void main() {
  testWidgets('cinematic zoom then right pan clamps, holds, restores original view and completes once', (tester) async {
    await _size(tester, const Size(600, 400));
    var completed = 0;
    void complete() => completed++;
    await _show(tester, complete: complete);
    final controller = _viewer(tester).transformationController!;
    controller.value = Matrix4.identity()..setEntry(0, 0, 1.2)..setEntry(1, 1, 1.2)
      ..setEntry(2, 2, 1.2)..setEntry(0, 3, -80)..setEntry(1, 3, -20);
    await _show(tester, request: 1, complete: complete);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(_x(tester), lessThan(-80));
    expect(completed, 0);
    expect(_viewer(tester).panEnabled, isFalse);
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1.2));
    final zoomedX = _x(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    final end = _x(tester);
    expect(end, lessThan(zoomedX - 30));
    final width = (_viewer(tester).child as SizedBox).width!;
    expect(end, greaterThanOrEqualTo(600 - width * controller.value.getMaxScaleOnAxis() - .001));
    await tester.pump(const Duration(milliseconds: 249));
    expect(_x(tester), closeTo(end, .0001));
    expect(completed, 0);
    await tester.pump(const Duration(milliseconds: 2));
    expect(completed, 1);
    await _show(tester, request: 1, complete: complete);
    await tester.pump(const Duration(seconds: 2));
    expect(completed, 1);
    expect(_x(tester), closeTo(end, .0001));
    await _show(tester, request: 1, restore: 1, complete: complete);
    expect(_x(tester), -80);
    expect(controller.value.entry(1, 3), -20);
    expect(controller.value.getMaxScaleOnAxis(), closeTo(1.2, .0001));
    await _close(tester);
  });
  testWidgets('wide viewport gets visible right travel and original view is restored' , (tester) async {
    await _size(tester, const Size(2000, 400));
    var completed = 0;
    await _show(tester, request: 1, complete: () => completed++);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    final zoomedX = _x(tester);
    await tester.pump(const Duration(milliseconds: 1251));
    expect(completed, 1);
    expect(_x(tester), lessThan(zoomedX - 200));
    expect(_viewer(tester).transformationController!.value.getMaxScaleOnAxis(), greaterThan(1));
    await _show(tester, request: 1, restore: 1, complete: () => completed++);
    expect(_x(tester), 0);
    expect(_viewer(tester).transformationController!.value.getMaxScaleOnAxis(), 1);
    await _close(tester);
  });
  testWidgets('ordinary mount has no pan and Reduce Motion finishes immediately', (tester) async {
    await _size(tester, const Size(600, 400));
    var completed = 0;
    await _show(tester, complete: () => completed++);
    await tester.pump(const Duration(seconds: 2));
    expect(completed, 0); expect(_x(tester), 0);
    await _show(tester, request: 1, reduced: true, complete: () => completed++);
    await tester.pump();
    expect(completed, 1); expect(_x(tester), 0);
    await _close(tester);
  });
  testWidgets('disposal cancels pan without delayed completion', (tester) async {
    await _size(tester, const Size(600, 400));
    var completed = 0;
    await _show(tester, request: 1, complete: () => completed++);
    await tester.pump(); await tester.pump(const Duration(milliseconds: 200));
    await _close(tester);
    expect(completed, 0);
  });
  testWidgets('Reduce Motion enabled during pan ends it without another move', (tester) async {
    await _size(tester, const Size(600, 400));
    var completed = 0;
    void complete() => completed++;
    await _show(tester, request: 1, complete: complete);
    await tester.pump(); await tester.pump(const Duration(milliseconds: 200));
    final reached = _x(tester);
    await _show(tester, request: 1, reduced: true, complete: complete);
    await tester.pump();
    expect(completed, 1); expect(_x(tester), reached);
    await _close(tester);
  });
  testWidgets('fresh authored QA blocks input, pans before Panel1 and preserves gameplay/storage', (tester) async {
    await _size(tester, const Size(800, 450));
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    await tester.pumpWidget(const MaterialApp(home: SuroyAdventureHexMapScreen(
      mapId: 'biringan', storyFacing: true,
      qaPreset: SuroyEndgameQaPreset.biringanManananggalReveal,
    )));
    await tester.pump();
    final court = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    final hp = {for (final b in court.beings) b.instanceId: (b.hp, b.hex)};
    expect(court.introductionPanRequest, 1);
    expect(tester.widget<AbsorbPointer>(find.byKey(const Key('k38_manananggal_pan_input'))).absorbing, isTrue);
    expect(find.byKey(const Key('k37_intro')), findsNothing);
    final hud = tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
    hud.onPass!();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('k37_intro')), findsNothing);
    for (var i = 0; i < 40; i++) { await tester.pump(const Duration(milliseconds: 50)); }
    expect(find.byKey(const Key('k37_intro')), findsOneWidget);
    final camera = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer, skipOffstage: false));
    expect(camera.transformationController!.value.getMaxScaleOnAxis(), 1);
    expect(camera.transformationController!.value.entry(0, 3), 0);
    final reached = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt, skipOffstage: false));
    expect({for (final b in reached.beings) b.instanceId: (b.hp, b.hex)}, hp);
    final afterHud = tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud, skipOffstage: false));
    expect(afterHud.round, hud.round);
    expect(afterHud.actionsRemaining, hud.actionsRemaining);
    expect(prefs.getKeys(), keys);
    await _close(tester);
  });
}
