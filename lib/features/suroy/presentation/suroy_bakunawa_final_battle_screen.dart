import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

import '../../story_panels/domain/story_panel_controller.dart';
import '../../story_panels/domain/story_panel_sequence.dart';
import '../../story_panels/presentation/story_panel_host.dart';
import '../domain/suroy_bakunawa_final_battle.dart';
import '../domain/suroy_bakunawa_final_battle_runtime.dart';
import 'suroy_bakunawa_battlefield_presentation.dart';
import 'suroy_bakunawa_story_panels.dart';

class SuroyBakunawaFinalBattleScreen extends StatefulWidget {
  const SuroyBakunawaFinalBattleScreen({super.key});

  @override
  State<SuroyBakunawaFinalBattleScreen> createState() =>
      _SuroyBakunawaFinalBattleScreenState();
}

class _SuroyBakunawaFinalBattleScreenState
    extends State<SuroyBakunawaFinalBattleScreen> {
  static const int _columns = 3;
  static const int _rows = 10;

  final SuroyBakunawaFinalBattleRuntime _runtime =
      const SuroyBakunawaFinalBattleRuntime();
  final StoryPanelController _panelController = StoryPanelController();

  late SuroyBakunawaRuntimeState _state;

  @override
  void initState() {
    super.initState();
    _state = _runtime.create();
  }

  void _apply(SuroyBakunawaRuntimeState next) {
    setState(() => _state = next);
    final event = next.panelEvent;
    if (event != null) {
      _showPanelFor(event);
    }
  }

  void _showPanelFor(StoryPanelSemanticEvent event) {
    final sequence = const SuroyBakunawaStoryPanelBinder().select(
      event: event,
      battle: _state.battle,
      anchorsCleared: _state.clearedAnchorHexes.length,
    );

    if (sequence == null) return;

    _panelController.start(sequence);
    setState(() {});
  }

  List<Offset> _centers(Size size) {
    final marginX = size.width * .11;
    final marginY = size.height * .07;
    final usableW = size.width - marginX * 2;
    final usableH = size.height - marginY * 2;
    final xStep = usableW / (_columns - .45);
    final yStep = usableH / (_rows - .15);

    return <Offset>[
      for (var row = 0; row < _rows; row++)
        for (var col = 0; col < _columns; col++)
          Offset(
            marginX +
                col * xStep +
                (row.isOdd ? xStep * .44 : 0),
            marginY + row * yStep,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final battlefield =
        SuroyBakunawaBattlefieldPresentation.fromBattle(_state.battle);

    return StoryPanelHost(
      controller: _panelController,
      child: PisonetScreenScaffold(
      title: 'BOOK 1 — FINAL BATTLE', baybayin: '',
        body: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final centers = _centers(size);
                  final radius =
                      (constraints.maxWidth / 9.2).clamp(24.0, 54.0);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/courts/approved_siquijor_map_v2.png',
                        fit: BoxFit.cover,
                      ),
                      _BakunawaStormLayer(presentation: battlefield),
                      if (battlefield.showSeaCoils)
                        const _BakunawaSeaCoils(),
                      if (battlefield.showHeadSilhouette)
                        const _BakunawaHeadSilhouette(),
                      if (battlefield.showAttackTelegraph)
                        const _BakunawaAttackTelegraph(),
                      if (battlefield.showInvocationGlow)
                        Positioned(
                          left: centers[19].dx - radius * .9,
                          top: centers[19].dy - radius * .9,
                          width: radius * 1.8,
                          height: radius * 1.8,
                          child: const IgnorePointer(
                            child: _InvocationGlow(),
                          ),
                        ),
                      for (var hex = 0; hex < 30; hex++)
                        Positioned(
                          left: centers[hex].dx - radius,
                          top: centers[hex].dy - radius,
                          width: radius * 2,
                          height: radius * 2,
                          child: GestureDetector(
                            key: Key('m24_hex_$hex'),
                            onTap: () => _apply(
                              _runtime.moveKaptan(_state, hex),
                            ),
                            child: CustomPaint(
                              painter: _HexPainter(
                                active: hex == _state.kaptanHex,
                                invocation: hex == 19,
                                anchor: _state.anchorHexes.contains(hex) &&
                                    !_state.clearedAnchorHexes.contains(hex),
                              ),
                            ),
                          ),
                        ),
                      for (final anchor in _state.anchorHexes)
                        if (!_state.clearedAnchorHexes.contains(anchor))
                          Positioned(
                            left: centers[anchor].dx - 28,
                            top: centers[anchor].dy - 54,
                            child: GestureDetector(
                              key: Key('m24_anchor_$anchor'),
                              onTap: () => _apply(
                                _runtime.clearAnchor(_state, anchor),
                              ),
                              child: _BattleToken(
                                icon: Icons.blur_circular,
                                label: 'GABA',
                                pulse: battlefield.showAnchorPulse,
                              ),
                            ),
                          ),
                      Positioned(
                        left: centers[_state.kaptanHex].dx - 30,
                        top: centers[_state.kaptanHex].dy - 28,
                        child: const _BattleToken(
                          key: Key('m24_kaptan_token'),
                          icon: Icons.flash_on,
                          label: 'KAPTAN',
                        ),
                      ),
                      for (final unit in _state.units)
                        Positioned(
                          left: centers[unit.hex].dx - 24,
                          top: centers[unit.hex].dy - 24,
                          child: _BattleToken(
                            key: Key('m24_gaba_${unit.id}'),
                            icon: Icons.dark_mode_outlined,
                            label: unit.beingId.toUpperCase(),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(
              width: 300,
              child: _BattleHud(
                state: _state,
                battlefield: battlefield,
                onBegin: () => _apply(_runtime.begin(_state)),
                onHolyRain: () =>
                    _apply(_runtime.castHolyRain(_state)),
                onSurvive: () =>
                    _apply(_runtime.surviveRound(_state)),
                onPressure: () =>
                    _apply(_runtime.applyPressure(_state)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BakunawaStormLayer extends StatelessWidget {
  const _BakunawaStormLayer({required this.presentation});

  final SuroyBakunawaBattlefieldPresentation presentation;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedContainer(
          key: const Key('m25_bakunawa_storm'),
          duration: const Duration(milliseconds: 700),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color.fromRGBO(
                  14,
                  17,
                  24,
                  presentation.stormIntensity,
                ),
                Color.fromRGBO(
                  18,
                  12,
                  27,
                  presentation.stormIntensity * .86,
                ),
                Color.fromRGBO(
                  4,
                  13,
                  20,
                  presentation.stormIntensity * .42,
                ),
              ],
            ),
          ),
        ),
      );
}

class _BakunawaSeaCoils extends StatelessWidget {
  const _BakunawaSeaCoils();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: Stack(
          key: Key('m25_bakunawa_coils'),
          children: [
            Align(
              alignment: Alignment(.82, -.16),
              child: _CoilArc(size: 150, rotation: .18),
            ),
            Align(
              alignment: Alignment(.68, .18),
              child: _CoilArc(size: 190, rotation: -.32),
            ),
            Align(
              alignment: Alignment(.88, .55),
              child: _CoilArc(size: 130, rotation: .42),
            ),
          ],
        ),
      );
}

class _CoilArc extends StatelessWidget {
  const _CoilArc({
    required this.size,
    required this.rotation,
  });

  final double size;
  final double rotation;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: rotation,
        child: Container(
          width: size,
          height: size * .42,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0x88554A66),
              width: 14,
            ),
            borderRadius: BorderRadius.circular(size),
          ),
        ),
      );
}

class _BakunawaHeadSilhouette extends StatelessWidget {
  const _BakunawaHeadSilhouette();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: Align(
          alignment: Alignment(.82, -.58),
          child: Icon(
            Icons.dark_mode,
            key: Key('m25_bakunawa_head'),
            size: 104,
            color: Color(0xAA16151C),
          ),
        ),
      );
}

class _BakunawaAttackTelegraph extends StatelessWidget {
  const _BakunawaAttackTelegraph();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Align(
          alignment: const Alignment(.18, .05),
          child: TweenAnimationBuilder<double>(
            key: const Key('m25_attack_telegraph'),
            tween: Tween<double>(begin: .72, end: 1),
            duration: const Duration(milliseconds: 850),
            curve: Curves.easeInOut,
            builder: (context, value, child) => Transform.scale(
              scale: value,
              child: Opacity(
                opacity: .42 + (.35 * value),
                child: child,
              ),
            ),
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE3A0B4),
                  width: 4,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFFFC0CB),
                  size: 42,
                ),
              ),
            ),
          ),
        ),
      );
}

class _InvocationGlow extends StatelessWidget {
  const _InvocationGlow();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        key: const Key('m25_invocation_glow'),
        tween: Tween<double>(begin: .74, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOut,
        builder: (context, value, child) => Opacity(
          opacity: .46 + (.45 * value),
          child: Transform.scale(
            scale: value,
            child: child,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x887FD8FF),
                blurRadius: 24,
                spreadRadius: 8,
              ),
            ],
            border: Border.all(
              color: const Color(0xFFB6EAFF),
              width: 3,
            ),
          ),
        ),
      );
}

class _BattleHud extends StatelessWidget {
  const _BattleHud({
    required this.state,
    required this.battlefield,
    required this.onBegin,
    required this.onHolyRain,
    required this.onSurvive,
    required this.onPressure,
  });

  final SuroyBakunawaRuntimeState state;
  final SuroyBakunawaBattlefieldPresentation battlefield;
  final VoidCallback onBegin;
  final VoidCallback onHolyRain;
  final VoidCallback onSurvive;
  final VoidCallback onPressure;

  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFF0A1215),
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'GABA BAKUNAWA',
              key: Key('m24_boss_title'),
              style: TextStyle(fontFamily: 'Cinzel', 
                color: MythicColors.brassBright,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              state.objective,
              key: const Key('m24_objective'),
              style: const TextStyle(
                color: Color(0xFFD9DED8),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              battlefield.caption,
              key: const Key('m25_battlefield_caption'),
              style: const TextStyle(
                color: Color(0xFF9FB8C2),
                fontSize: 10,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 14),
            Text('PHASE: ${state.battle.phase.name.toUpperCase()}'),
            Text('ROUND: ${state.battle.round}'),
            Text('KAPTAN GUARD: ${state.battle.kaptanGuard}'),
            Text(
              'ANCHORS: ${state.clearedAnchorHexes.length}/${state.anchorHexes.length}',
            ),
            Text(
              'HOLY RAIN: ${state.battle.holyRainCasts}/2',
            ),
            Text('ACTIVE GABA: ${state.units.length}'),
            const SizedBox(height: 18),
            if (state.battle.phase == SuroyBakunawaBattlePhase.dormant)
              PisonetOrnateButton(
 key: const Key('m24_begin_battle'), onPressed: onBegin,
 primary: true, label: 'BEGIN FINAL BATTLE',
),
            if (state.holyRainReady)
              PisonetOrnateButton(
 key: const Key('m24_holy_rain'), onPressed: onHolyRain,
 primary: true, label: 'HOLY RAIN',
),
            if (state.battle.phase ==
                    SuroyBakunawaBattlePhase.exposed ||
                state.battle.phase ==
                    SuroyBakunawaBattlePhase.partialEmergence ||
                state.battle.phase ==
                    SuroyBakunawaBattlePhase.anchorBreak)
              PisonetOrnateButton(
 key: const Key('m24_survive_round'), onPressed: onSurvive,
 label: 'SURVIVE ROUND',
),
            if (!state.battle.finished)
              PisonetOrnateButton(
 key: const Key('m24_apply_pressure'), onPressed: onPressure,
 label: 'APPLY GABA PRESSURE',
),
            if (state.battle.finished) ...[
              const SizedBox(height: 10),
              Text(
                state.battle.phase == SuroyBakunawaBattlePhase.victory
                    ? 'VICTORY'
                    : 'DEFEAT',
                key: const Key('m24_result'),
                style: const TextStyle(fontFamily: 'Cinzel', 
                  color: MythicColors.brassBright,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ],
        ),
      );
}

class _BattleToken extends StatelessWidget {
  const _BattleToken({
    super.key,
    required this.icon,
    required this.label,
    this.pulse = false,
  });

  final IconData icon;
  final String label;
  final bool pulse;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        duration: const Duration(milliseconds: 650),
        scale: pulse ? 1.08 : 1,
        child: Container(
        constraints: const BoxConstraints(minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xE6161A1D),
          border: Border.all(color: const Color(0xFFFFD86B)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFFD86B), size: 18),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: MythicColors.brassBright,
                fontSize: 7,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
}

class _HexPainter extends CustomPainter {
  const _HexPainter({
    required this.active,
    required this.invocation,
    required this.anchor,
  });

  final bool active;
  final bool invocation;
  final bool anchor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .45;
    final path = Path();

    for (var i = 0; i < 6; i++) {
      final angle = -math.pi / 2 + math.pi / 3 * i;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? 3 : 1.2
      ..color = active
          ? const Color(0xFFFFE074)
          : invocation
              ? const Color(0xFF7FD8FF)
              : anchor
                  ? const Color(0xFFC58AD5)
                  : const Color(0x557A8A8E);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HexPainter oldDelegate) =>
      oldDelegate.active != active ||
      oldDelegate.invocation != invocation ||
      oldDelegate.anchor != anchor;
}
