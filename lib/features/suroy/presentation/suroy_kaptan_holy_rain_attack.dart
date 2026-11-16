import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;
import 'suroy_action_presentation_scope.dart';
import 'suroy_kaptan_court_art.dart';
import 'suroy_kapre_defeat_court_cinematic.dart'
    show SuroyGabaWaterBlastEffect, SuroyKapreImpactPresentation;
import 'suroy_kaptan_tribute_arrival.dart';
import 'suroy_gaba_bakunawa_court_art.dart';

/// A single Court attack presentation. The caller must commit Holy Rain in the
/// existing final-battle runtime before mounting this effect; painting does
/// not change the boss, the Coin, the guard, or a turn.
class SuroyKaptanHolyRainAttack extends StatefulWidget {
  const SuroyKaptanHolyRainAttack({
    super.key,
    required this.geometry,
    required this.castNumber,
    this.kaptanHex = SuroyKaptanTributeCourtArrival.arrivalCourtHex,
  }) : assert(castNumber == 1 || castNumber == 2);

  static const duration = Duration(milliseconds: 1950);
  final SuroyPixelCourtOverlayGeometry geometry;
  final int castNumber;
  final int kaptanHex;

  @override
  State<SuroyKaptanHolyRainAttack> createState() =>
      _SuroyKaptanHolyRainAttackState();
}

class _SuroyKaptanHolyRainAttackState extends State<SuroyKaptanHolyRainAttack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SuroyKaptanHolyRainAttack.duration,
  );
  SuroyActionPresentationActivity? _activity;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = SuroyActionPresentationScope.of(context);
    if (!identical(next, _activity)) {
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
        key: const Key('ch19_kaptan_holy_rain_court_attack'),
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CustomPaint(
                  key: const Key('ch19_kaptan_holy_rain_impact'),
                  painter: _HolyRainPainter(
                    court: widget.geometry.centers,
                    progress: _controller.value,
                    secondCast: widget.castNumber == 2,
                  ),
                ),
                SuroyKaptanTributeCourtArrival(
                  geometry: widget.geometry,
                  hex: widget.kaptanHex,
                  state: SuroyKaptanPresentationState.holyRainAttack,
                  revealProgress: 1,
                  summonSettle: 1,
                  animationProgress: _controller.value,
                ),
              ],
            ),
          ),
        ),
      );
}

class _HolyRainPainter extends CustomPainter {
  const _HolyRainPainter({
    required this.court,
    required this.progress,
    required this.secondCast,
  });
  final List<Offset> court;
  final double progress;
  final bool secondCast;

  @override
  void paint(Canvas canvas, Size size) {
    final start = secondCast ? .25 : .31;
    final strike = ((progress - start) / .46).clamp(0.0, 1.0).toDouble();
    if (strike <= 0) return;
    final fade = (1 - ((progress - .75) / .25).clamp(0.0, 1.0)).toDouble();
    if (fade <= 0) return;
    // Rain crosses the entire Court. Damage is applied only to hostile units
    // by the battle runtime, not by the locations of these visual bolts.
    final count = secondCast ? 12 : 9;
    for (var i = 0; i < count; i++) {
      final interval = i / (count + 2);
      final strength = math.sin(((strike - interval) / .56)
          .clamp(0.0, 1.0) * math.pi) * fade;
      if (strength <= 0) continue;
      final x = size.width * (i + .6) / (count + .2);
      final end = Offset(x, size.height * (.32 + (i % 4) * .17));
      final bolt = Path()
        ..moveTo(x - size.width * .07, -size.height * .08)
        ..lineTo(x + size.width * .018, size.height * .19)
        ..lineTo(x - size.width * .025, size.height * .34)
        ..lineTo(end.dx + size.width * .023, end.dy - 29)
        ..lineTo(end.dx, end.dy);
      canvas.drawPath(bolt, Paint()
        ..color = const Color(0xFF77CBFF).withValues(alpha: .66 * strength)
        ..strokeWidth = secondCast ? 13 : 10
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
      canvas.drawPath(bolt, Paint()
        ..color = const Color(0xFFFFFFD1).withValues(alpha: .95 * strength)
        ..strokeWidth = secondCast ? 4 : 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke);
    }
    final impact = Rect.fromCircle(
      center: court.isNotEmpty ? court[court.length ~/ 2] : size.center(Offset.zero),
      radius: (secondCast ? 55 : 42) * (1 + strike * .55),
    );
    canvas.drawOval(impact, Paint()
      ..color = const Color(0xFFFFDE83)
          .withValues(alpha: (1 - strike) * .55 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5);
  }

  @override
  bool shouldRepaint(covariant _HolyRainPainter old) =>
      court != old.court || progress != old.progress ||
      secondCast != old.secondCast;
}

/// Ranged strike to one visible GABA target. Target validation and one-hit
/// defeat happen in the final-battle runtime before the animation begins.
class SuroyKaptanKidlatSuntokAttack extends StatefulWidget {
  const SuroyKaptanKidlatSuntokAttack({
    super.key, required this.geometry, required this.targetHex,
    this.startHex = SuroyKaptanTributeCourtArrival.arrivalCourtHex,
    this.returnToStart = false,
  });

  static const duration = Duration(milliseconds: 1050);
  final SuroyPixelCourtOverlayGeometry geometry;
  final int targetHex;
  final int startHex;
  final bool returnToStart;

  @override
  State<SuroyKaptanKidlatSuntokAttack> createState() =>
      _SuroyKaptanKidlatSuntokAttackState();
}

class _SuroyKaptanKidlatSuntokAttackState
    extends State<SuroyKaptanKidlatSuntokAttack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this, duration: SuroyKaptanKidlatSuntokAttack.duration,
  );
  SuroyActionPresentationActivity? _activity;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = SuroyActionPresentationScope.of(context);
    if (!identical(next, _activity)) {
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
        key: const Key('ch19_kaptan_kidlat_suntok_court_attack'),
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final centers = widget.geometry.centers;
              if (centers.length <= widget.targetHex ||
                  centers.length <= widget.startHex ||
                  widget.targetHex < 0 || widget.startHex < 0) {
                return const SizedBox.shrink();
              }
              final from = centers[widget.startHex];
              final to = centers[widget.targetHex];
              final progress = _controller.value;
              final outward = Curves.easeInCubic.transform(
                  ((progress - .12) / (widget.returnToStart ? .48 : .64))
                      .clamp(0.0, 1.0).toDouble());
              final travel = widget.returnToStart && progress > .60
                  ? 1 - Curves.easeOutCubic.transform(
                      ((progress - .60) / .40).clamp(0.0, 1.0).toDouble())
                  : outward;
              return Stack(fit: StackFit.expand, children: <Widget>[
                CustomPaint(
                  key: const Key('ch19_kaptan_kidlat_suntok_impact'),
                  painter: _KidlatSuntokPainter(
                    from: from,
                    to: to,
                    progress: _controller.value,
                  ),
                ),
                SuroyKaptanTributeCourtArrival(
                  geometry: widget.geometry,
                  hex: widget.targetHex,
                  centerOverride: Offset.lerp(from, to, travel),
                  state: SuroyKaptanPresentationState.kidlatSuntokAttack,
                  animationProgress: _controller.value,
                ),
              ]);
            },
          ),
        ),
      );
}

class _KidlatSuntokPainter extends CustomPainter {
  const _KidlatSuntokPainter({
    required this.from, required this.to, required this.progress,
  });
  final Offset from;
  final Offset to;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final travel = ((progress - .2) / .48).clamp(0.0, 1.0).toDouble();
    if (travel <= 0) return;
    final end = Offset.lerp(from, to, travel)!;
    final direction = to - from;
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..lineTo(from.dx + direction.dx * travel * .38,
          from.dy + direction.dy * travel * .38 - 17)
      ..lineTo(from.dx + direction.dx * travel * .70,
          from.dy + direction.dy * travel * .70 + 12)
      ..lineTo(end.dx, end.dy);
    final fade = (1 - ((progress - .78) / .22).clamp(0.0, 1.0)).toDouble();
    canvas.drawPath(path, Paint()
      ..color = const Color(0xFF73CAFF).withValues(alpha: .8 * fade)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawPath(path, Paint()
      ..color = const Color(0xFFFFFFD3).withValues(alpha: fade)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke);
    if (travel >= 1) {
      canvas.drawCircle(to, 30 * (1 + progress - .68), Paint()
        ..color = const Color(0xFFFFE3A2)
            .withValues(alpha: .5 * fade));
    }
  }

  @override
  bool shouldRepaint(covariant _KidlatSuntokPainter old) =>
      from != old.from || to != old.to || progress != old.progress;
}

/// The same corrupted water attack that struck Kapre, aimed from Bakunawa
/// at Kaptan's current Court hex. Presentation never changes the battle state.
class SuroyBakunawaFullWaterBlast extends StatelessWidget {
  const SuroyBakunawaFullWaterBlast({super.key, required this.geometry,
      required this.kaptanHex});
  static const duration = SuroyKapreImpactPresentation.duration;
  final SuroyPixelCourtOverlayGeometry geometry;
  final int kaptanHex;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    key: const Key('ch19_bakunawa_full_water_blast'),
    child: IgnorePointer(child: LayoutBuilder(builder: (context, constraints) =>
      TweenAnimationBuilder<double>(
      duration: SuroyKapreImpactPresentation.blastDurationFor(
          MediaQuery.of(context).disableAnimations),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final centers = geometry.centers;
        if (centers.length <= 26 || kaptanHex < 0 ||
            kaptanHex >= centers.length) return const SizedBox.shrink();
        return SuroyGabaWaterBlastEffect(
          source: SuroyGabaBakunawaVisualIdentity.mouthOnCourt(
              Size(constraints.maxWidth, constraints.maxHeight)),
          center: centers[kaptanHex],
          radius: geometry.radii[kaptanHex], progress: value,
        );
      },
    ))),
  );
}
