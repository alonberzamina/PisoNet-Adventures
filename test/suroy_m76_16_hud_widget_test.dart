import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';

Finder runtime(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

const _tray = <SuroyPixelHudCoin>[
  SuroyPixelHudCoin(name: 'ASWANG', coinKey: 'being:aswang', qty: 1),
  SuroyPixelHudCoin(name: 'DUWENDE', coinKey: 'being:duwende', qty: 1),
  SuroyPixelHudCoin(name: 'KAPRE', coinKey: 'being:kapre', qty: 1),
  SuroyPixelHudCoin(name: 'TIKBALANG', coinKey: 'being:tikbalang', qty: 1),
];

Widget _hud({
  int round = 1,
  bool playerTurn = true,
  bool moveReady = true,
  bool attackReady = true,
  bool hideChrome = false,
  bool showTrayWhenChromeHidden = false,
  int actionsRemaining = 5,
  List<SuroyPixelHudCoin> tray = _tray,
  VoidCallback? onPass,
  VoidCallback? onObjectiveAction,
  String? objectiveTitle,
  String? objectiveProgress,
  String? objectiveActionLabel,
  Widget Function(BuildContext, SuroyPixelCourtControls)? courtBuilder,
  ValueChanged<String>? onBeingSelected,
  Future<bool> Function(String, int)? onMoveRequested,
  bool Function(String)? canMoveBeing,
}) =>
    SuroyPixelCombatHud(
      court: const SizedBox.shrink(),
      onExit: () {},
      round: round,
      playerTurn: playerTurn,
      moveReady: moveReady,
      attackReady: attackReady,
      hideChrome: hideChrome,
      showTrayWhenChromeHidden: showTrayWhenChromeHidden,
      actionsRemaining: actionsRemaining,
      leftLabel: 'PARTY',
      leftStatus: '4/4 - ASWANG 50/50',
      rightLabel: 'GABA',
      rightStatus: '0 ACTIVE - WAVE 0/3',
      trayCoins: tray,
      onPass: onPass,
      objectiveTitle: objectiveTitle,
      objectiveProgress: objectiveProgress,
      objectiveActionLabel: objectiveActionLabel,
      onObjectiveAction: onObjectiveAction,
      courtBuilder: courtBuilder,
      onBeingSelected: onBeingSelected,
      onMoveRequested: onMoveRequested,
      canMoveBeing: canMoveBeing,
    );

void _setSize(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(960, 540);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  testWidgets('Found Gold Coin stays in the bottom HUD during Court dialogue',
      (tester) async {
    _setSize(tester);
    await tester.pumpWidget(MaterialApp(home: _hud(
      hideChrome: true,
      showTrayWhenChromeHidden: true,
      tray: const <SuroyPixelHudCoin>[
        SuroyPixelHudCoin(
          name: 'GOLD KAPTAN', coinKey: 'story:gold_kaptan', qty: 1,
        ),
      ],
    )));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('k10585_suroy_bottom_hud')), findsOneWidget);
    expect(find.byKey(const Key('k1065_gold_kaptan_coin_art')), findsOneWidget);
    expect(find.byKey(const Key('k10585_suroy_top_hud')), findsNothing);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.3 mounts the copied production HUD and exact-hex court', (
    tester,
  ) async {
    _setSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: _hud(
          onPass: () {},
          courtBuilder: (context, controls) => SuroyPixelCourt(
            mapAsset: 'assets/courts/davao_region_court_16.png',
            controls: controls,
            beings: const <SuroyPixelCourtVisualBeing>[],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(runtime('_GameplayStatusBar'), findsOneWidget);
    expect(runtime('_CompactBottomHud'), findsOneWidget);
    expect(runtime('_SeamlessSiquijorCourt'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('PARTY'), findsOneWidget);
    expect(find.text('GABA'), findsOneWidget);
    expect(find.text('MAYA'), findsNothing);
    expect(find.text('DIEGO'), findsNothing);
    expect(find.textContaining('\u2665'), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.8 MOVE spending is supplied by Suroy shared actions, not the HUD', (
    tester,
  ) async {
    _setSize(tester);
    var actionsRemaining = 5;
    SuroyPixelCourtControls? controls;
    var acceptedMoves = 0;
    String? selectedId;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(builder: (context, update) {
        return _hud(
          actionsRemaining: actionsRemaining,
          moveReady: actionsRemaining > 0,
          attackReady: actionsRemaining > 0,
          onBeingSelected: (id) => selectedId = id,
          canMoveBeing: (_) => actionsRemaining > 0,
          onMoveRequested: (id, hex) async {
            if (id != 'ally' || hex != 16 || actionsRemaining <= 0) {
              return false;
            }
            update(() => actionsRemaining--);
            acceptedMoves++;
            return true;
          },
          courtBuilder: (context, value) {
            controls = value;
            return const SizedBox.shrink();
          },
        );
      }),
    ));
    controls!.onBeingSelected!('ally');
    expect(selectedId, 'ally');
    expect(controls!.actionsRemaining, 5);
    expect(await controls!.onMoveRequested!('ally', 16), isTrue);
    await tester.pump();
    expect(acceptedMoves, 1);
    expect(actionsRemaining, 4);
    expect(controls!.actionsRemaining, 4);
    expect(controls!.canMoveBeing!('ally'), isTrue);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.4.1 rejected MOVE does not spend HUD actions', (tester) async {
    _setSize(tester);
    SuroyPixelCourtControls? controls;
    await tester.pumpWidget(MaterialApp(
      home: _hud(
        onMoveRequested: (id, hex) async => false,
        canMoveBeing: (_) => true,
        courtBuilder: (context, value) {
          controls = value;
          return const SizedBox.shrink();
        },
      ),
    ));
    expect(await controls!.onMoveRequested!('ally', 99), isFalse);
    await tester.pump();
    expect(controls!.actionsRemaining, 5);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.4.1 PASS delegates once and displays the supplied round', (
    tester,
  ) async {
    _setSize(tester);
    var turn = SuroyPveTurnState.begin(const <String>['ally']).consumeMove('ally');
    var passes = 0;
    await tester.pumpWidget(MaterialApp(
      home: StatefulBuilder(builder: (context, update) => _hud(
        round: turn.round,
        moveReady: turn.canMove('ally'),
        attackReady: turn.canAttack('ally'),
        onPass: () {
          passes++;
          update(() => turn = turn.beginNextRound(const <String>['ally']));
        },
      )),
    ));
    await tester.tap(find.text('PASS'));
    await tester.pump(const Duration(milliseconds: 1));
    expect(passes, 1);
    expect(turn.round, 2);
    expect(find.text('MAYA'), findsNothing);
    expect(find.text('DIEGO'), findsNothing);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.4.1 GABA phase blocks PASS', (tester) async {
    _setSize(tester);
    var passes = 0;
    await tester.pumpWidget(MaterialApp(
      home: _hud(playerTurn: false, onPass: () => passes++),
    ));
    await tester.tap(find.text('PASS'));
    await tester.pump();
    expect(passes, 0);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.4.1 objective action delegates without inventing progress', (
    tester,
  ) async {
    _setSize(tester);
    var holds = 0;
    await tester.pumpWidget(MaterialApp(
      home: _hud(
        objectiveTitle: 'Hold the Ground',
        objectiveProgress: '0/3 ROUNDS',
        objectiveActionLabel: 'HOLD POSITION',
        onObjectiveAction: () => holds++,
      ),
    ));
    expect(
      find.byKey(const Key('m76_16_7_center_objective_status')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const Key('m76_16_7_center_objective_action')),
    );
    await tester.pump();
    expect(holds, 1);
    expect(find.textContaining('0/3 ROUNDS'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('M76.16.4.1 an empty Suroy tray is safe', (tester) async {
    _setSize(tester);
    await tester.pumpWidget(MaterialApp(home: _hud(tray: const [])));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('anchored-coin-0')), findsNothing);
    expect(runtime('_CompactBottomHud'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });
}
