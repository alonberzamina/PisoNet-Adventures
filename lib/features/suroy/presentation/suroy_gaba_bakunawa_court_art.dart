import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'suroy_bakunawa_battlefield_presentation.dart';
import 'suroy_kapre_defeat_court_cinematic.dart'
    show SuroyKapreImpactPresentation;

/// Approved M77.36K.10.66 visual identity for the dedicated Bakunawa.
///
/// The PNG is deliberately a normal, uncorrupted Bakunawa. GABA is applied as
/// a Court presentation effect so the creature keeps one canonical identity
/// and uses the same purple/red corruption language as ordinary GABA Beings.
/// Importing this file does not reveal Bakunawa or start the final battle.
abstract final class SuroyGabaBakunawaVisualIdentity {
  static const revision = 'm77.36k.10.66.v1';
  static const assetPath =
      'assets/beings/bakunawa/bakunawa_court_master.png';
  static const semanticsLabel = 'GABA Bakunawa';

  static const sourcePixelWidth = 1620;
  static const sourcePixelHeight = 971;
  static const courtWidth = 560.0;
  static const courtHeight = 336.0;
  // The approved portrait faces left. Its open mouth is near (42, 343)
  // in the 1620 x 971 master, staged at the Court's right center.
  static Offset mouthOnCourt(Size court) => Offset(
    court.width - courtWidth + courtWidth * (42 / sourcePixelWidth),
    (court.height - courtHeight) / 2 +
        courtHeight * (343 / sourcePixelHeight),
  );
  static const courtColumnSpan = 5;
  static const courtRowSpan = 3;

  static const stagedOnPhysicalRight = true;
  static const facesPhysicalLeftTowardTrio = true;
  static const hasTransparentBackground = true;
  static const hasBakedGabaCorruption = false;
  static const usesDedicatedBakunawaIdentity = true;
}

class SuroyGabaBakunawaPhaseStyle {
  const SuroyGabaBakunawaPhaseStyle({
    required this.visible,
    required this.opacity,
    required this.scale,
    required this.gabaAuraStrength,
    required this.shrouded,
  });

  final bool visible;
  final double opacity;
  final double scale;
  final double gabaAuraStrength;
  final bool shrouded;

  static SuroyGabaBakunawaPhaseStyle forPhase(
    SuroyBakunawaVisualPhase phase,
  ) =>
      switch (phase) {
        SuroyBakunawaVisualPhase.hidden =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: false,
            opacity: 0,
            scale: .92,
            gabaAuraStrength: 0,
            shrouded: true,
          ),
        SuroyBakunawaVisualPhase.partialEmergence =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: true,
            opacity: .58,
            scale: .96,
            gabaAuraStrength: .62,
            shrouded: true,
          ),
        SuroyBakunawaVisualPhase.shrouded =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: true,
            opacity: .72,
            scale: .98,
            gabaAuraStrength: .82,
            shrouded: true,
          ),
        SuroyBakunawaVisualPhase.exposed =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: true,
            opacity: 1,
            scale: 1,
            gabaAuraStrength: 1,
            shrouded: false,
          ),
        SuroyBakunawaVisualPhase.finalInvocation =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: true,
            opacity: 1,
            scale: 1.03,
            gabaAuraStrength: .88,
            shrouded: false,
          ),
        SuroyBakunawaVisualPhase.defeated =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: true,
            opacity: .24,
            scale: .84,
            gabaAuraStrength: .12,
            shrouded: false,
          ),
        SuroyBakunawaVisualPhase.overwhelmed =>
          const SuroyGabaBakunawaPhaseStyle(
            visible: true,
            opacity: 1,
            scale: 1.06,
            gabaAuraStrength: 1,
            shrouded: false,
          ),
      };
}

/// Dormant, reusable Court surface for K.10.68 and the established climax.
/// K.10.66 intentionally leaves this widget unmounted.
class SuroyGabaBakunawaCourtArt extends StatelessWidget {
  const SuroyGabaBakunawaCourtArt({
    super.key,
    required this.phase,
    this.attackPulse = 0,
    this.attackPlaying = false,
    this.width = SuroyGabaBakunawaVisualIdentity.courtWidth,
    this.height = SuroyGabaBakunawaVisualIdentity.courtHeight,
  });

  final SuroyBakunawaVisualPhase phase;
  final int attackPulse;
  final bool attackPlaying;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = SuroyGabaBakunawaPhaseStyle.forPhase(phase);
    if (!style.visible) return SizedBox(width: width, height: height);

    Widget creature = Image.asset(
      SuroyGabaBakunawaVisualIdentity.assetPath,
      key: const Key('k1066_normal_bakunawa_source'),
      fit: BoxFit.contain,
      alignment: Alignment.center,
      filterQuality: FilterQuality.high,
    );
    if (style.shrouded) {
      creature = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFF111827),
          BlendMode.modulate,
        ),
        child: creature,
      );
    }

    return Semantics(
      label: SuroyGabaBakunawaVisualIdentity.semanticsLabel,
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: <Widget>[
            if (style.gabaAuraStrength > 0)
              Opacity(
                opacity: style.gabaAuraStrength,
                child: const _SuroyBakunawaGabaAura(
                  key: Key('k1066_bakunawa_gaba_aura'),
                ),
              ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 520),
              opacity: style.opacity,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 520),
                scale: style.scale,
                child: !attackPlaying ? creature :
                    TweenAnimationBuilder<double>(
                  key: ValueKey<String>('bakunawa_full_water_blast_$attackPulse'),
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: SuroyKapreImpactPresentation.blastDurationFor(
                      MediaQuery.maybeOf(context)?.disableAnimations == true),
                  builder: (context, progress, child) {
                    final strike = math.sin(progress * math.pi);
                    return Transform.translate(
                      offset: Offset(-18 * strike, -5 * strike),
                      child: Transform.scale(
                        scale: 1 + .06 * strike, child: child),
                    );
                  },
                  child: creature,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Matches the approved Court GABA palette and 2200 ms pulse used by the
/// ordinary GABA presentation. Reduce Motion freezes one readable aura frame.
class _SuroyBakunawaGabaAura extends StatefulWidget {
  const _SuroyBakunawaGabaAura({super.key});

  @override
  State<_SuroyBakunawaGabaAura> createState() =>
      _SuroyBakunawaGabaAuraState();
}

class _SuroyBakunawaGabaAuraState extends State<_SuroyBakunawaGabaAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller
        ..stop()
        ..value = .18;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _SuroyBakunawaGabaAuraPainter(_controller.value),
          child: const SizedBox.expand(),
        ),
      );
}

class _SuroyBakunawaGabaAuraPainter extends CustomPainter {
  const _SuroyBakunawaGabaAuraPainter(this.progress);

  final double progress;

  Path _blob(Size size, double phase, double radius) {
    final center = Offset(size.width * .5, size.height * .54);
    final path = Path();
    const samples = 72;
    for (var i = 0; i <= samples; i++) {
      final angle = math.pi * 2 * i / samples;
      final wave = math.sin(angle * 5 + phase) * .075 +
          math.sin(angle * 8 - phase * 1.35) * .042;
      final point = Offset(
        center.dx + math.cos(angle) * radius * (1 + wave) * 1.58,
        center.dy + math.sin(angle) * radius * (1 + wave) * .82,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final phase = progress * math.pi * 2;
    final pulse = .92 + .12 * ((math.sin(phase) + 1) / 2);
    final radius = math.min(size.width / 2.8, size.height / 1.9) * pulse;
    final outer = _blob(size, phase, radius);
    final inner = _blob(size, -phase * 1.18, radius * .82);

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0xB04A126F),
            Color(0x9930164C),
            Color(0x66220B35),
            Color(0x00170A24),
          ],
          stops: <double>[0, .45, .76, 1],
        ).createShader(outer.getBounds())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      inner,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0x8FC6283D),
            Color(0x667A1732),
            Color(0x001A0A20),
          ],
          stops: <double>[0, .46, 1],
        ).createShader(inner.getBounds())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..color = const Color(0xC76E238F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, size.width * .009)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  @override
  bool shouldRepaint(_SuroyBakunawaGabaAuraPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
