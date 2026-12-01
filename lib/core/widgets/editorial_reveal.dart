import 'package:flutter/material.dart';

/// Lightweight, CanvasKit/WebGL-safe editorial reveal transition
/// (staggered fade + gentle upward glide) that respects reduced-motion settings
/// without creating excessive GPU saveLayer/RepaintBoundary overhead during route transitions.
class EditorialReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const EditorialReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.offsetY = 12,
  });

  @override
  State<EditorialReveal> createState() => _EditorialRevealState();
}

class _EditorialRevealState extends State<EditorialReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100),
      end: Offset.zero,
    ).animate(curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Static GPU-friendly radial glow orb for luxury dark hero backgrounds.
/// Avoids infinite 60fps WebGL texture repaints during scrolling and route transitions.
class EditorialAmbientGlow extends StatelessWidget {
  final double size;
  final Color color;
  final Duration duration;

  const EditorialAmbientGlow({
    super.key,
    required this.size,
    required this.color,
    this.duration = const Duration(seconds: 6),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}

/// Smooth GPU-safe hover lift & subtle parallax translation frame.
/// Avoids 3D perspective Matrix4 clipping/flicker artifacts in Flutter Web CanvasKit.
class EditorialTiltFrame extends StatefulWidget {
  final Widget child;
  final double maxTiltRadians;

  const EditorialTiltFrame({
    super.key,
    required this.child,
    this.maxTiltRadians = 0.045,
  });

  @override
  State<EditorialTiltFrame> createState() => _EditorialTiltFrameState();
}

class _EditorialTiltFrameState extends State<EditorialTiltFrame> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) return widget.child;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.018 : 1.0,
        duration: const Duration(milliseconds: 260),
        curve: const Cubic(0.22, 1.0, 0.36, 1.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: const Cubic(0.22, 1.0, 0.36, 1.0),
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Refined one-shot + hover-triggered champagne sheen for primary CTAs.
/// Runs cleanly on entrance and on hover instead of continuous 60fps background repaints.
class EditorialGoldShimmer extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;

  const EditorialGoldShimmer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(30)),
  });

  @override
  State<EditorialGoldShimmer> createState() => _EditorialGoldShimmerState();
}

class _EditorialGoldShimmerState extends State<EditorialGoldShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _playedInitial = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_playedInitial || MediaQuery.disableAnimationsOf(context)) return;
    _playedInitial = true;
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) _controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _triggerSweep() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    if (!_controller.isAnimating) {
      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return MouseRegion(
      onEnter: (_) => _triggerSweep(),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    if (!_controller.isAnimating) return const SizedBox.shrink();
                    final sweep = (_controller.value * 2.6) - 1.3;
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(sweep - 0.35, -0.6),
                          end: Alignment(sweep + 0.35, 0.6),
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.28),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Smooth count-up animation for integer KPIs and metrics.
class AnimatedStatNumber extends StatelessWidget {
  final int value;
  final TextStyle style;

  const AnimatedStatNumber({
    super.key,
    required this.value,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text('$value', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      builder: (context, val, _) => Text('${val.round()}', style: style),
    );
  }
}
