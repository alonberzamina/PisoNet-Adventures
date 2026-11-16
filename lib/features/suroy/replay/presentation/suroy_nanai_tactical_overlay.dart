import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../app/mythic_ui.dart';

import '../domain/suroy_replay_nanai_feedback.dart';

class SuroyNanaiTacticalOverlay extends StatefulWidget {
  const SuroyNanaiTacticalOverlay({
    super.key,
    required this.feedback,
    required this.onDismiss,
  });

  final SuroyNanaiTacticalFeedback feedback;
  final VoidCallback onDismiss;

  @override
  State<SuroyNanaiTacticalOverlay> createState() =>
      _SuroyNanaiTacticalOverlayState();
}

class _SuroyNanaiTacticalOverlayState
    extends State<SuroyNanaiTacticalOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fireflies = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _fireflies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label:
            'Nanai tactical guidance. ${widget.feedback.title}. ${widget.feedback.message}',
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Material(
            key: const Key('m63_nanai_tactical_overlay'),
            color: Colors.transparent,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 108,
                  height: 138,
                  child: AnimatedBuilder(
                    animation: _fireflies,
                    builder: (context, child) => CustomPaint(
                      key: const Key('m63_nanai_fireflies'),
                      painter: _NanaiFireflyPainter(_fireflies.value),
                      child: child,
                    ),
                    child: Image.asset(
                      'assets/tutorial/nanai/balete_herbalist.png',
                      key: const Key('m63_nanai_portrait'),
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 74, bottom: 72),
                  child: Container(
                    key: const Key('m63_nanai_message_bubble'),
                    padding: const EdgeInsets.fromLTRB(12, 9, 6, 10),
                    decoration: BoxDecoration(
                      color: const Color(0xF20A1712),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF8FE6B5),
                        width: 1.4,
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x99000000),
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'MANGKUKUALAM · NANAI',
                                style: TextStyle(
                                  color: Color(0xFF8FE6B5),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: .8,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.feedback.title,
                                style: const TextStyle(
                                  color: MythicColors.brassBright,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.feedback.message,
                                style: const TextStyle(
                                  color: MythicColors.ink,
                                  fontSize: 11,
                                  height: 1.22,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: const Key('m63_nanai_dismiss'),
                          tooltip: 'Hide Nanai guidance',
                          onPressed: widget.onDismiss,
                          visualDensity: VisualDensity.compact,
                          iconSize: 16,
                          color: Colors.white70,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _NanaiFireflyPainter extends CustomPainter {
  const _NanaiFireflyPainter(this.phase);

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    const points = <Offset>[
      Offset(.18, .26),
      Offset(.72, .18),
      Offset(.84, .44),
      Offset(.36, .62),
      Offset(.68, .78),
    ];

    for (var index = 0; index < points.length; index++) {
      final base = points[index];
      final angle = (phase + index / points.length) * math.pi * 2;
      final center = Offset(
        size.width * base.dx + math.sin(angle) * 4,
        size.height * base.dy + math.cos(angle * .8) * 5,
      );
      final pulse = .45 + .45 * (math.sin(angle * 1.4) + 1) / 2;
      canvas.drawCircle(
        center,
        5.5,
        Paint()..color = const Color(0x558FE6B5).withValues(alpha: pulse * .32),
      );
      canvas.drawCircle(
        center,
        1.5,
        Paint()..color = const Color(0xFFFFE9A8).withValues(alpha: pulse),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NanaiFireflyPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
