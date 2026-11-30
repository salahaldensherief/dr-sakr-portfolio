import 'package:flutter/material.dart';

/// Tasteful editorial reveal transition (staggered fade + subtle upward glide + micro-scale)
/// that automatically respects system reduced-motion settings.
class EditorialReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double beginScale;

  const EditorialReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 560),
    this.offsetY = 18,
    this.beginScale = 0.975,
  });

  @override
  State<EditorialReveal> createState() => _EditorialRevealState();
}

class _EditorialRevealState extends State<EditorialReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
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
    _scale = Tween<double>(begin: widget.beginScale, end: 1.0).animate(curve);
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
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _opacity,
        child: SlideTransition(
          position: _slide,
          child: ScaleTransition(
            scale: _scale,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Slow breathing ambient radial orb for luxury dark hero backgrounds.
class EditorialAmbientGlow extends StatefulWidget {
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
  State<EditorialAmbientGlow> createState() => _EditorialAmbientGlowState();
}

class _EditorialAmbientGlowState extends State<EditorialAmbientGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Transform.scale(
            scale: 0.92 + (t * 0.16),
            child: Opacity(
              opacity: 0.72 + (t * 0.28),
              child: child,
            ),
          );
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [widget.color, Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive 3D perspective tilt frame that responds smoothly to pointer hover.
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
  Offset _normalized = Offset.zero;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (reducedMotion) return widget.child;

    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _normalized = Offset.zero;
          }),
          onHover: (event) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            if (w <= 0 || h <= 0) return;
            final nx = ((event.localPosition.dx / w) - 0.5) * 2;
            final ny = ((event.localPosition.dy / h) - 0.5) * 2;
            setState(() {
              _normalized = Offset(nx.clamp(-1.0, 1.0), ny.clamp(-1.0, 1.0));
            });
          },
          child: TweenAnimationBuilder<Offset>(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            tween: Tween<Offset>(end: _normalized),
            builder: (context, offset, child) {
              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(-offset.dy * widget.maxTiltRadians)
                ..rotateY(offset.dx * widget.maxTiltRadians)
                ..scaleByDouble(_hovered ? 1.015 : 1.0, _hovered ? 1.015 : 1.0, 1.0, 1.0);
              return Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: child,
              );
            },
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// Subtle periodic diagonal light sheen for hero primary CTAs.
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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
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
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return RepaintBoundary(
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
                    // Sweep across during first 35% of cycle, pause gently for the rest.
                    final v = _controller.value;
                    if (v > 0.38) return const SizedBox.shrink();
                    final sweep = (v / 0.38) * 2.6 - 1.3;
                    return FractionallySizedBox(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: DecoratedBox(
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
      duration: const Duration(milliseconds: 780),
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      builder: (context, val, _) => Text('${val.round()}', style: style),
    );
  }
}
