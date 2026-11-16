import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A brief live-defeat camera impact. It owns no gameplay or persisted state.
/// Kept mounted around the same Court so its camera/selection state survives.
class SuroyTiyanakDefeatImpact extends StatefulWidget {
  const SuroyTiyanakDefeatImpact({
    super.key,
    required this.active,
    required this.onComplete,
    required this.child,
  });

  static const duration = Duration(milliseconds: 1100);
  final bool active;
  final VoidCallback onComplete;
  final Widget child;

  @override
  State<SuroyTiyanakDefeatImpact> createState() => _SuroyTiyanakDefeatImpactState();
}

class _SuroyTiyanakDefeatImpactState extends State<SuroyTiyanakDefeatImpact>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this, duration: SuroyTiyanakDefeatImpact.duration, value: 1,
  )..addStatusListener(_status);
  bool _started = false;
  bool _reported = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant SuroyTiyanakDefeatImpact oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (!widget.active) {
      _started = false;
      _reported = false;
      _controller.stop();
      _controller.value = 1;
      return;
    }
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _started = true;
      _controller.stop();
      _controller.value = 1;
      _complete();
      return;
    }
    if (!_started) {
      _started = true;
      _reported = false;
      _controller.forward(from: 0);
    }
  }

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.active && _started) {
      _complete();
    }
  }

  void _complete() {
    if (_reported || !widget.active) return;
    _reported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.active) widget.onComplete();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final amplitude = math.min(18.0, MediaQuery.sizeOf(context).shortestSide * .025);
    return PopScope(
      canPop: !widget.active,
      child: AbsorbPointer(
        absorbing: widget.active,
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            child: widget.child,
            builder: (context, child) {
              final t = _controller.value;
              // Strong initial vibration decays over ~800ms, then holds still.
              final remaining = widget.active && !reducedMotion
                  ? (1 - t / .74).clamp(0.0, 1.0).toDouble() : 0.0;
              final envelope = remaining * remaining;
              final x = math.sin(t * math.pi * 28) * amplitude * envelope;
              final y = math.sin(t * math.pi * 37) * amplitude * .42 * envelope;
              return Transform.translate(
                key: const Key('k31_tiyanak_shake_offset'),
                offset: Offset(x, y),
                child: Transform.scale(
                  // Small overscan hides exposed screen edges during impact.
                  key: const Key('k31_tiyanak_shake_scale'),
                  scale: 1 + .065 * envelope,
                  child: child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
