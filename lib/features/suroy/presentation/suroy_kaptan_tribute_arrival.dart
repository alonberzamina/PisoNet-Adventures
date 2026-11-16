import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

import '../domain/suroy_bakunawa_final_battle.dart';
import '../domain/suroy_bakunawa_final_battle_runtime.dart';
import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;
import 'suroy_action_presentation_scope.dart';
import 'suroy_kaptan_court_art.dart';

/// The visual arrival uses the existing live Court geometry and Kaptan asset.
/// It owns no combat state and never creates a second battle screen.
class SuroyKaptanTributeCourtArrival extends StatelessWidget {
  // Court hex IDs are zone-local. ID 1 is the hex labeled 22 on screen.
  static const int arrivalCourtHex = 1;

  const SuroyKaptanTributeCourtArrival({
    super.key,
    required this.geometry,
    this.hex = arrivalCourtHex,
    this.state = SuroyKaptanPresentationState.tributeArrival,
    this.revealProgress = 1,
    this.summonSettle = 1,
    this.animationProgress,
    this.centerOverride,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final int hex;
  final SuroyKaptanPresentationState state;
  final double revealProgress;
  final double summonSettle;
  /// Finite combat pose timing; arrival still uses its reveal timing.
  final double? animationProgress;
  final Offset? centerOverride;

  @override
  Widget build(BuildContext context) {
    final center = centerOverride ?? geometry.centers[hex];
    final width = geometry.radii[hex] * 2.7;
    final height = geometry.radii[hex] * 4.1;
    return Positioned(
      key: const Key('k1072_kaptan_live_court_arrival'),
      left: center.dx - width / 2,
      top: center.dy - height * .82,
      width: width,
      height: height,
      child: IgnorePointer(
        child: Opacity(
          opacity: revealProgress.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, height * (1 - revealProgress) * .09 -
                height * .028 * (1 - summonSettle)),
            child: Transform.scale(
              alignment: Alignment.bottomCenter,
              scale: .84 + .16 * revealProgress,
              child: ClipRect(
                clipper: _KaptanSummonRevealClipper(revealProgress),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    SuroyKaptanSummonAura(
                      revealProgress: revealProgress,
                    ),
                    SuroyKaptanCourtArt(
                      state: state,
                      animationProgress: animationProgress ?? revealProgress,
                      width: width,
                      height: height,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Court-only Tribute: the trio's hexes flash, lightning hits visible hex 22,
/// then Kaptan rises through a bottom-up summon reveal and settles on the hex.
/// The existing Coin and Tribute commit own gameplay; this owns visuals only.
class SuroyKaptanTributeSummonEffect extends StatefulWidget {
  const SuroyKaptanTributeSummonEffect({
    super.key,
    required this.geometry,
    required this.sacrificeHexes,
  });

  static const duration = Duration(milliseconds: 3200);

  final SuroyPixelCourtOverlayGeometry geometry;
  final List<int> sacrificeHexes;

  @override
  State<SuroyKaptanTributeSummonEffect> createState() =>
      _SuroyKaptanTributeSummonEffectState();
}

class _SuroyKaptanTributeSummonEffectState
    extends State<SuroyKaptanTributeSummonEffect>
    with SingleTickerProviderStateMixin {
  SuroyActionPresentationActivity? _activity;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SuroyKaptanTributeSummonEffect.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = SuroyActionPresentationScope.of(context);
    if (!identical(_activity, next)) {
      _activity?.removeAll(<AnimationController>[_controller]);
      _activity = next;
      _activity?.addAll(<AnimationController>[_controller]);
    }
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _activity?.removeAll(<AnimationController>[_controller]);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    key: const Key('k1073_tribute_summon_effect'),
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          final revealing = Curves.easeOutCubic.transform(
            ((progress - .47) / .41).clamp(0.0, 1.0).toDouble(),
          );
          final settle = ((progress - .83) / .17)
              .clamp(0.0, 1.0).toDouble();
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  key: const Key('k1075_kaptan_lightning_strike'),
                  painter: _KaptanLightningSummonPainter(
                    geometry: widget.geometry,
                    sacrificeHexes: widget.sacrificeHexes,
                    progress: progress,
                  ),
                ),
              ),
              SuroyKaptanTributeCourtArrival(
                geometry: widget.geometry,
                revealProgress: revealing,
                summonSettle: settle,
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// Kaptan's persistent gold-and-sky presence, tied to his Court figure.
/// Reduced Motion shows the same aura without its breathing pulse.
class SuroyKaptanSummonAura extends StatefulWidget {
  const SuroyKaptanSummonAura({
    super.key,
    required this.revealProgress,
  });

  final double revealProgress;

  @override
  State<SuroyKaptanSummonAura> createState() =>
      _SuroyKaptanSummonAuraState();
}

class _SuroyKaptanSummonAuraState extends State<SuroyKaptanSummonAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _pulse.stop();
      _pulse.value = .5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    builder: (context, child) => CustomPaint(
      key: const Key('k1075_kaptan_persistent_aura'),
      painter: _KaptanPersistentAuraPainter(
        pulse: _pulse.value,
        strength: widget.revealProgress,
      ),
    ),
  );
}

class _KaptanPersistentAuraPainter extends CustomPainter {
  const _KaptanPersistentAuraPainter({
    required this.pulse,
    required this.strength,
  });

  final double pulse;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = strength.clamp(0.0, 1.0).toDouble();
    if (opacity <= 0) return;
    // Keep the halo legible at its quietest point while leaving the figure
    // unobscured: every light layer is painted behind Kaptan's artwork.
    final breathe = .88 + .12 * pulse;
    final outerSky = Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .48),
      width: size.width * 1.36,
      height: size.height * 1.16,
    );
    canvas.drawOval(outerSky, Paint()
      ..shader = RadialGradient(colors: <Color>[
        const Color(0xFFFFE7A0)
            .withValues(alpha: .26 * opacity * breathe),
        const Color(0xFF83CFFF)
            .withValues(alpha: .32 * opacity * breathe),
        Colors.transparent,
      ], stops: const <double>[0, .48, 1]).createShader(outerSky)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    final sky = Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .49),
      width: size.width * 1.12,
      height: size.height * 1.02,
    );
    canvas.drawOval(sky, Paint()
      ..shader = RadialGradient(colors: <Color>[
        const Color(0xFFFFE08B)
            .withValues(alpha: .63 * opacity * breathe),
        const Color(0xFF8FD8FF)
            .withValues(alpha: .34 * opacity * breathe),
        Colors.transparent,
      ], stops: const <double>[0, .50, 1]).createShader(sky)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));

    final ground = Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .90),
      width: size.width * 1.04,
      height: size.height * .14,
    );
    canvas.drawOval(ground, Paint()
      ..color = const Color(0xFFFFD36A)
          .withValues(alpha: .76 * opacity * breathe)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    for (final side in <double>[-1, 1]) {
      final filament = Path()
        ..moveTo(size.width * (.5 + side * .27), size.height * .84)
        ..quadraticBezierTo(size.width * (.5 + side * .58),
            size.height * .48, size.width * (.5 + side * .31),
            size.height * .14);
      canvas.drawPath(filament, Paint()
        ..color = const Color(0xFFFFE6A1)
            .withValues(alpha: .53 * opacity * breathe)
        ..strokeWidth = math.max(1, size.width * .020)
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    }
  }

  @override
  bool shouldRepaint(covariant _KaptanPersistentAuraPainter old) =>
      old.pulse != pulse || old.strength != strength;
}

class _KaptanSummonRevealClipper extends CustomClipper<Rect> {
  const _KaptanSummonRevealClipper(this.reveal);

  final double reveal;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    0, size.height * (1 - reveal.clamp(0.0, 1.0).toDouble()),
    size.width, size.height,
  );

  @override
  bool shouldReclip(covariant _KaptanSummonRevealClipper old) =>
      old.reveal != reveal;
}

class _KaptanLightningSummonPainter extends CustomPainter {
  const _KaptanLightningSummonPainter({
    required this.geometry,
    required this.sacrificeHexes,
    required this.progress,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final List<int> sacrificeHexes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final hex = SuroyKaptanTributeCourtArrival.arrivalCourtHex;
    final impact = geometry.centers[hex];
    final radius = geometry.radii[hex];

    // The three Beings answer the Tribute where they stood. No travelling dots.
    if (progress < .33) {
      for (var i = 0; i < sacrificeHexes.length; i++) {
        final sourceHex = sacrificeHexes[i];
        if (sourceHex < 0 || sourceHex >= geometry.centers.length) continue;
        final t = ((progress - i * .055) / .22).clamp(0.0, 1.0).toDouble();
        if (t <= 0) continue;
        final strength = math.sin(t * math.pi) * .32;
        final source = geometry.centers[sourceHex];
        final glow = Rect.fromCenter(center: source,
            width: geometry.radii[sourceHex] * 1.5,
            height: geometry.radii[sourceHex] * .55);
        canvas.drawOval(glow, Paint()
          ..shader = RadialGradient(colors: <Color>[
            const Color(0xFFFFE47D).withValues(alpha: strength),
            Colors.transparent,
          ]).createShader(glow));
      }
    }

    // Dim the Court so the strike reads over bright terrain and GABA art.
    final charge = progress < .15
        ? (progress / .15).clamp(0.0, 1.0).toDouble()
        : progress < .63
            ? 1.0
            : (1 - (progress - .63) / .20).clamp(0.0, 1.0).toDouble();
    if (charge > 0) {
      canvas.drawRect(Offset.zero & size, Paint()
        ..color = const Color(0xFF08131F)
            .withValues(alpha: charge * .50));
    }

    // Sustained, high-contrast lightning connects the sky to visible hex 22.
    final strike = ((progress - .16) / .14).clamp(0.0, 1.0).toDouble();
    if (strike > 0 && progress < .63) {
      final flash = progress < .30
          ? Curves.easeOutCubic.transform(strike)
          : (1 - (progress - .30) / .33).clamp(0.0, 1.0).toDouble();
      final bolt = Path()
        ..moveTo(impact.dx + radius * .72, 0)
        ..lineTo(impact.dx - radius * .25, impact.dy * .23)
        ..lineTo(impact.dx + radius * .43, impact.dy * .38)
        ..lineTo(impact.dx - radius * .38, impact.dy * .62)
        ..lineTo(impact.dx + radius * .15, impact.dy * .78)
        ..lineTo(impact.dx, impact.dy);
      canvas.drawPath(bolt, Paint()
        ..color = const Color(0xFF6BBEFF).withValues(alpha: flash * .93)
        ..strokeWidth = radius * .72
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
      canvas.drawPath(bolt, Paint()
        ..color = const Color(0xFFFFFBDB).withValues(alpha: flash)
        ..strokeWidth = math.max(4, radius * .12)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke);
      for (final side in <double>[-1, 1]) {
        final branch = Path()
          ..moveTo(impact.dx - radius * .38, impact.dy * .62)
          ..lineTo(impact.dx + side * radius * .72, impact.dy * .69)
          ..lineTo(impact.dx + side * radius * 1.04, impact.dy * .79);
        canvas.drawPath(branch, Paint()
          ..color = const Color(0xFFE8F7FF).withValues(alpha: flash * .8)
          ..strokeWidth = math.max(2, radius * .04)
          ..style = PaintingStyle.stroke);
      }
      final strikeGround = Rect.fromCenter(center: impact,
          width: radius * 2.0, height: radius * .84);
      canvas.drawOval(strikeGround, Paint()
        ..color = const Color(0xFFFFF2B6)
            .withValues(alpha: flash * .82)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    }

    // A second sustained impact grows out of the first instead of strobing.
    final second = ((progress - .34) / .15).clamp(0.0, 1.0).toDouble();
    if (second > 0 && progress < .70) {
      final strength = second *
          (1 - ((progress - .49) / .21).clamp(0.0, 1.0).toDouble());
      final fork = Path()
        ..moveTo(impact.dx - radius * .75, 0)
        ..lineTo(impact.dx + radius * .25, impact.dy * .27)
        ..lineTo(impact.dx - radius * .30, impact.dy * .48)
        ..lineTo(impact.dx + radius * .26, impact.dy * .72)
        ..lineTo(impact.dx, impact.dy);
      canvas.drawPath(fork, Paint()
        ..color = const Color(0xFF78CEFF).withValues(alpha: .86 * strength)
        ..strokeWidth = radius * .54
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 19));
      canvas.drawPath(fork, Paint()
        ..color = const Color(0xFFFFF8CE).withValues(alpha: strength)
        ..strokeWidth = math.max(4, radius * .105)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke);
      final impactRing = Rect.fromCenter(center: impact,
          width: radius * (1.2 + second * 1.8),
          height: radius * (.42 + second * .78));
      canvas.drawOval(impactRing, Paint()
        ..color = const Color(0xFFFFDC88).withValues(alpha: .70 * strength)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, radius * .095)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    }

    // Ground bloom carries the reveal; it fades after Kaptan settles.
    final bloom = ((progress - .32) / .6).clamp(0.0, 1.0).toDouble();
    if (bloom > 0) {
      final strength = math.sin(bloom * math.pi) * .7;
      final ground = Rect.fromCenter(center: impact,
          width: radius * (1.1 + bloom * 2),
          height: radius * (.35 + bloom * .75));
      canvas.drawOval(ground, Paint()
        ..shader = RadialGradient(colors: <Color>[
          const Color(0xFFFFF3BD).withValues(alpha: strength),
          const Color(0xFFFFCB64).withValues(alpha: strength * .42),
          Colors.transparent,
        ]).createShader(ground));
      for (var i = 0; i < 7; i++) {
        final spread = (i - 3) / 3;
        final ray = Path()
          ..moveTo(impact.dx, impact.dy)
          ..lineTo(impact.dx + spread * radius * (1.3 + bloom),
              impact.dy - radius * (.12 + bloom * .58));
        canvas.drawPath(ray, Paint()
          ..color = const Color(0xFFFFE47D)
              .withValues(alpha: strength * .4)
          ..strokeWidth = math.max(1, radius * .017)
          ..style = PaintingStyle.stroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KaptanLightningSummonPainter old) =>
      old.progress != progress || old.geometry != geometry ||
      old.sacrificeHexes != sacrificeHexes;
}

class SuroyKaptanClimaxHandoffPrompt extends StatelessWidget {
  const SuroyKaptanClimaxHandoffPrompt({
    super.key,
    required this.saving,
    required this.onBegin,
    this.qaPreview = false,
    this.error,
  });

  final bool saving;
  final VoidCallback onBegin;
  final bool qaPreview;
  final String? error;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: qaPreview ? const Color(0x55081319)
            : const Color(0xC9081319),
        child: Align(
          alignment: qaPreview ? Alignment.bottomCenter : Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: OrnateFrame(
              padding: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('KAPTAN HAS ARRIVED',
                      style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright,
                          fontSize: 19, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    const Text('Begin the battle against GABA Bakunawa.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: MythicColors.ink)),
                    if (qaPreview) const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('QA PREVIEW · STORY SAVE UNCHANGED',
                          style: TextStyle(color: MythicColors.muted, fontSize: 11)),
                    ),
                    if (error != null) Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(error!, textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFFFA8A8))),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: SuroyUi.primaryButton(context),
                      key: const Key('k1072_begin_live_climax'),
                      onPressed: saving ? null : onBegin,
                      child: Text(saving ? 'SAVING…' : 'BEGIN FINAL BATTLE'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class SuroyKaptanClimaxLiveControls extends StatelessWidget {
  const SuroyKaptanClimaxLiveControls({
    super.key,
    required this.battle,
    required this.saving,
    required this.onHolyRain,
    required this.onSurviveRound,
    required this.onVictory,
    required this.onRetry,
    this.qaPreview = false,
    this.error,
  });

  final SuroyBakunawaRuntimeState battle;
  final bool saving;
  final VoidCallback onHolyRain;
  final VoidCallback onSurviveRound;
  final VoidCallback onVictory;
  final VoidCallback onRetry;
  final bool qaPreview;
  final String? error;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: OrnateFrame(
              padding: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(battle.objective,
                    key: const Key('k1072_live_climax_objective'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MythicColors.ink, fontSize: 12)),
                  if (error != null) Text(error!,
                    style: const TextStyle(color: Color(0xFFFFA8A8))),
                  if (battle.battle.finished)
                    Text(battle.battle.phase == SuroyBakunawaBattlePhase.victory
                        ? 'BAKUNAWA DEFEATED' : 'KAPTAN OVERWHELMED',
                      style: const TextStyle(color: MythicColors.brassBright)),
                  if (battle.battle.phase == SuroyBakunawaBattlePhase.victory)
                    FilledButton(
                      style: SuroyUi.primaryButton(context),
                      key: Key(qaPreview
                          ? 'k1074_replay_qa_climax'
                          : 'k1073_enter_chapter20'),
                      onPressed: saving ? null : (qaPreview ? onRetry : onVictory),
                      child: Text(saving ? 'SAVING…' :
                          (qaPreview ? 'REPLAY QA BATTLE' : 'ENTER CHAPTER 20')),
                    ),
                  if (qaPreview && battle.battle.finished)
                    const Text('QA PREVIEW · STORY SAVE UNCHANGED',
                      key: Key('k1074_qa_climax_notice'),
                      style: TextStyle(color: MythicColors.muted, fontSize: 11)),
                  if (battle.battle.phase == SuroyBakunawaBattlePhase.failure)
                    FilledButton(
                      style: SuroyUi.primaryButton(context),
                      key: const Key('k1073_retry_climax'),
                      onPressed: saving ? null : onRetry,
                      child: Text(saving ? 'SAVING…' : 'RETRY THE BATTLE'),
                    ),
                  if (!battle.battle.finished) Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      if (battle.holyRainReady)
                        FilledButton(
                          style: SuroyUi.primaryButton(context),
                          key: const Key('k1072_live_holy_rain'),
                          onPressed: saving ? null : onHolyRain,
                          child: const Text('HOLY RAIN')),
                      if (battle.battle.phase ==
                              SuroyBakunawaBattlePhase.partialEmergence ||
                          battle.battle.phase ==
                              SuroyBakunawaBattlePhase.anchorBreak ||
                          battle.battle.phase == SuroyBakunawaBattlePhase.exposed)
                        OutlinedButton(
                          style: SuroyUi.secondaryButton(context),
                          key: const Key('k1072_live_survive_round'),
                          onPressed: saving ? null : onSurviveRound,
                          child: const Text('END ROUND')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
