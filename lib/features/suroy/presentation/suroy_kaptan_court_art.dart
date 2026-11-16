import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Approved M77.36K.10.67 visual identity for Kaptan.
///
/// The source is one faceless precolonial Visayan sky ruler. Presentation
/// states add light, motion and impact around that stable identity. Importing
/// this file does not consume the Coin, begin Tribute or manifest Kaptan.
abstract final class SuroyKaptanVisualIdentity {
  static const revision = 'm77.36k.10.67.v2.faceless';
  static const assetPath = 'assets/beings/kaptan/kaptan_court_master.png';
  static const semanticsLabel = 'Kaptan';

  static const sourcePixelWidth = 1024;
  static const sourcePixelHeight = 1536;
  static const courtWidth = 210.0;
  static const courtHeight = 330.0;
  static const gameplayOccupancyHexCount = 1;
  static const presentationRowSpan = 2;

  static const stagedOnPhysicalLeft = true;
  static const facesPhysicalRightTowardBakunawa = true;
  static const hasTransparentBackground = true;
  static const isFaceless = true;
  static const usesGreekDeityImagery = false;
  static const usesDedicatedKaptanIdentity = true;
}

enum SuroyKaptanPresentationState {
  tributeArrival,
  idle,
  movement,
  holyRainAttack,
  kidlatSuntokAttack,
  hit,
  departureDefeat,
  victory,
}

class SuroyKaptanPresentationStyle {
  const SuroyKaptanPresentationStyle({
    required this.opacity,
    required this.scale,
    required this.offset,
    required this.rotation,
    required this.goldAuraStrength,
    required this.skyAuraStrength,
    required this.showHolyRain,
    required this.hitTint,
    required this.showDepartureMotes,
  });

  final double opacity;
  final double scale;
  final Offset offset;
  final double rotation;
  final double goldAuraStrength;
  final double skyAuraStrength;
  final bool showHolyRain;
  final bool hitTint;
  final bool showDepartureMotes;

  static SuroyKaptanPresentationStyle forState(
    SuroyKaptanPresentationState state,
  ) =>
      switch (state) {
        SuroyKaptanPresentationState.tributeArrival =>
          const SuroyKaptanPresentationStyle(
            opacity: 1,
            scale: 1.08,
            offset: Offset(0, .025),
            rotation: 0,
            goldAuraStrength: 1,
            skyAuraStrength: .64,
            showHolyRain: false,
            hitTint: false,
            showDepartureMotes: false,
          ),
        SuroyKaptanPresentationState.idle =>
          const SuroyKaptanPresentationStyle(
            opacity: 1,
            scale: 1,
            offset: Offset.zero,
            rotation: 0,
            goldAuraStrength: .24,
            skyAuraStrength: .18,
            showHolyRain: false,
            hitTint: false,
            showDepartureMotes: false,
          ),
        SuroyKaptanPresentationState.movement =>
          const SuroyKaptanPresentationStyle(
            opacity: 1,
            scale: .98,
            offset: Offset(.055, -.012),
            rotation: -.018,
            goldAuraStrength: .28,
            skyAuraStrength: .34,
            showHolyRain: false,
            hitTint: false,
            showDepartureMotes: false,
          ),
        SuroyKaptanPresentationState.holyRainAttack =>
          const SuroyKaptanPresentationStyle(
            opacity: 1,
            scale: 1.06,
            offset: Offset(.018, -.025),
            rotation: 0,
            goldAuraStrength: .92,
            skyAuraStrength: 1,
            showHolyRain: true,
            hitTint: false,
            showDepartureMotes: false,
          ),
        SuroyKaptanPresentationState.kidlatSuntokAttack =>
          const SuroyKaptanPresentationStyle(
            opacity: 1,
            scale: 1.04,
            offset: Offset(.02, -.015),
            rotation: 0,
            goldAuraStrength: .52,
            skyAuraStrength: .82,
            showHolyRain: false,
            hitTint: false,
            showDepartureMotes: false,
          ),
        SuroyKaptanPresentationState.hit =>
          const SuroyKaptanPresentationStyle(
            opacity: .74,
            scale: .94,
            offset: Offset(-.035, .018),
            rotation: .025,
            goldAuraStrength: .08,
            skyAuraStrength: .12,
            showHolyRain: false,
            hitTint: true,
            showDepartureMotes: false,
          ),
        SuroyKaptanPresentationState.departureDefeat =>
          const SuroyKaptanPresentationStyle(
            opacity: .24,
            scale: .86,
            offset: Offset(0, -.07),
            rotation: 0,
            goldAuraStrength: .14,
            skyAuraStrength: .1,
            showHolyRain: false,
            hitTint: false,
            showDepartureMotes: true,
          ),
        SuroyKaptanPresentationState.victory =>
          const SuroyKaptanPresentationStyle(
            opacity: 1,
            scale: 1.05,
            offset: Offset(0, -.018),
            rotation: 0,
            goldAuraStrength: .86,
            skyAuraStrength: .58,
            showHolyRain: false,
            hitTint: false,
            showDepartureMotes: false,
          ),
      };
}

/// Dormant reusable Kaptan surface for K.10.72 and the established climax.
/// K.10.67 deliberately leaves it unmounted.
class SuroyKaptanCourtArt extends StatelessWidget {
  const SuroyKaptanCourtArt({
    super.key,
    required this.state,
    this.animationProgress = 1,
    this.width = SuroyKaptanVisualIdentity.courtWidth,
    this.height = SuroyKaptanVisualIdentity.courtHeight,
  });

  final SuroyKaptanPresentationState state;
  final double animationProgress;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = SuroyKaptanPresentationStyle.forState(state);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 480);

    Widget source = _KaptanPoseFrame(
      state: state,
      progress: animationProgress,
    );
    if (style.hitTint) {
      source = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFF9C4450),
          BlendMode.modulate,
        ),
        child: source,
      );
    }

    return Semantics(
      label: SuroyKaptanVisualIdentity.semanticsLabel,
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              key: const Key('k1067_kaptan_sky_aura'),
              painter: _SuroyKaptanSkyAuraPainter(
                goldStrength: style.goldAuraStrength,
                skyStrength: style.skyAuraStrength,
                showHolyRain: style.showHolyRain,
                showDepartureMotes: style.showDepartureMotes,
              ),
            ),
            AnimatedOpacity(
              duration: duration,
              opacity: style.opacity,
              child: AnimatedScale(
                duration: duration,
                scale: style.scale,
                child: Transform.translate(
                  offset: Offset(
                    style.offset.dx * width,
                    style.offset.dy * height,
                  ),
                  child: Transform.rotate(
                    angle: style.rotation,
                    child: source,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pose art is independent of the Court's effects and combat ownership.
/// Progress comes from the presentation that owns each finite action.
class _KaptanPoseFrame extends StatefulWidget {
  const _KaptanPoseFrame({required this.state, required this.progress});

  final SuroyKaptanPresentationState state;
  final double progress;

  @override
  State<_KaptanPoseFrame> createState() => _KaptanPoseFrameState();
}

class _KaptanPoseFrameState extends State<_KaptanPoseFrame>
    with SingleTickerProviderStateMixin {
  static const _folder = 'assets/beings/kaptan/';
  bool _framesPrecached = false;
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_framesPrecached) {
      _framesPrecached = true;
      for (final file in <String>[
        'kaptan_summon_1.png', 'kaptan_summon_2.png',
        'kaptan_idle_2.png', 'kaptan_move_1.png',
        'kaptan_attack_1.png', 'kaptan_attack_2.png',
        'kaptan_defeat_1.png', 'kaptan_defeat_2.png',
      ]) {
        precacheImage(AssetImage('$_folder$file'), context);
      }
    }
    _syncIdle();
  }

  @override
  void didUpdateWidget(covariant _KaptanPoseFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _syncIdle();
  }

  void _syncIdle() {
    if (MediaQuery.of(context).disableAnimations ||
        widget.state != SuroyKaptanPresentationState.idle) {
      _idle.stop();
      _idle.value = 0;
    } else if (!_idle.isAnimating) {
      _idle.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _idle,
    builder: (context, child) {
      final t = widget.progress.clamp(0.0, 1.0).toDouble();
      final reduced = MediaQuery.of(context).disableAnimations;
      final path = switch (widget.state) {
        SuroyKaptanPresentationState.tributeArrival when !reduced && t < .42 =>
          '${_folder}kaptan_summon_1.png',
        SuroyKaptanPresentationState.tributeArrival when !reduced && t < .80 =>
          '${_folder}kaptan_summon_2.png',
        SuroyKaptanPresentationState.idle when !reduced && _idle.value > .63 =>
          '${_folder}kaptan_idle_2.png',
        SuroyKaptanPresentationState.movement when !reduced && t < .90 =>
          '${_folder}kaptan_move_1.png',
        SuroyKaptanPresentationState.holyRainAttack when !reduced && t < .48 =>
          '${_folder}kaptan_attack_1.png',
        SuroyKaptanPresentationState.holyRainAttack when !reduced && t < .90 =>
          '${_folder}kaptan_attack_2.png',
        SuroyKaptanPresentationState.kidlatSuntokAttack when !reduced && t < .48 =>
          '${_folder}kaptan_attack_1.png',
        SuroyKaptanPresentationState.kidlatSuntokAttack when !reduced && t < .90 =>
          '${_folder}kaptan_attack_2.png',
        SuroyKaptanPresentationState.departureDefeat when t < .55 =>
          '${_folder}kaptan_defeat_1.png',
        SuroyKaptanPresentationState.departureDefeat =>
          '${_folder}kaptan_defeat_2.png',
        _ => SuroyKaptanVisualIdentity.assetPath,
      };
      return Image.asset(
        path,
        key: const Key('k1067_kaptan_master_source'),
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        filterQuality: FilterQuality.high,
      );
    },
  );
}

class _SuroyKaptanSkyAuraPainter extends CustomPainter {
  const _SuroyKaptanSkyAuraPainter({
    required this.goldStrength,
    required this.skyStrength,
    required this.showHolyRain,
    required this.showDepartureMotes,
  });

  final double goldStrength;
  final double skyStrength;
  final bool showHolyRain;
  final bool showDepartureMotes;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .5, size.height * .5);
    if (goldStrength > 0) {
      final bounds = Rect.fromCenter(
        center: center,
        width: size.width * .92,
        height: size.height * .92,
      );
      canvas.drawOval(
        bounds,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFFFFD76A)
                  .withValues(alpha: .34 * goldStrength),
              const Color(0xFFFFB52E)
                  .withValues(alpha: .12 * goldStrength),
              Colors.transparent,
            ],
            stops: const <double>[0, .58, 1],
          ).createShader(bounds)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    if (skyStrength > 0) {
      final sky = Paint()
        ..color = const Color(0xFF62D8FF)
            .withValues(alpha: .58 * skyStrength)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, size.width * .014)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawArc(
        Rect.fromCenter(
          center: center,
          width: size.width * .74,
          height: size.height * .88,
        ),
        -math.pi * .72,
        math.pi * 1.42,
        false,
        sky,
      );
    }
    if (showHolyRain) {
      final bolt = Paint()
        ..color = const Color(0xFFEFFFFF)
        ..strokeWidth = math.max(2, size.width * .018)
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      for (var i = 0; i < 5; i++) {
        final x = size.width * (.15 + i * .175);
        final path = Path()
          ..moveTo(x, size.height * .02)
          ..lineTo(x - size.width * .025, size.height * .13)
          ..lineTo(x + size.width * .018, size.height * .20)
          ..lineTo(x - size.width * .012, size.height * .31);
        canvas.drawPath(path, bolt);
      }
    }
    if (showDepartureMotes) {
      final mote = Paint()..color = const Color(0x99FFD873);
      for (var i = 0; i < 12; i++) {
        final angle = i * math.pi * 2 / 12;
        canvas.drawCircle(
          Offset(
            center.dx + math.cos(angle) * size.width * .38,
            center.dy + math.sin(angle) * size.height * .42,
          ),
          1.8 + (i % 3),
          mote,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SuroyKaptanSkyAuraPainter oldDelegate) =>
      oldDelegate.goldStrength != goldStrength ||
      oldDelegate.skyStrength != skyStrength ||
      oldDelegate.showHolyRain != showHolyRain ||
      oldDelegate.showDepartureMotes != showDepartureMotes;
}
