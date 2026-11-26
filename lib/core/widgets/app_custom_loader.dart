import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Ported from SNS.Web's `circle-loader` component: an aura + three
/// counter-spinning rings around a morphing, pulsing core, with an optional
/// message fading in underneath. There's no static SVG/GIF for this on the
/// web side — it's built entirely from CSS animations — so this is a
/// from-scratch Flutter recreation of the same visual, not an asset port.
///
/// Two modes, both this one widget:
///  - Inline (default): just the loader, sized to [size] — drop it anywhere
///    a small/medium loading state is needed (a section, a card, a button).
///  - [overlay]: fills the screen with a dimmed scrim behind a centered,
///    larger loader and blocks taps — mirrors the reference's
///    `GlobalLoaderService.show()`, which also locks page scroll.
class AppCustomLoader extends StatefulWidget {
  const AppCustomLoader({super.key, this.message, this.size = 140})
    : overlay = false;

  const AppCustomLoader.overlay({super.key, this.message})
    : overlay = true,
      size = 140;

  /// Text shown under the loader, e.g. "جاري تحميل اللغة..." while a
  /// language switch is in flight. Omit for an icon-only loader.
  final String? message;

  /// Diameter of the ring/core cluster (message text sits below it).
  final double size;

  /// Full-screen dimmed, tap-blocking presentation vs. an inline widget.
  final bool overlay;

  @override
  State<AppCustomLoader> createState() => _AppCustomLoaderState();
}

class _AppCustomLoaderState extends State<AppCustomLoader>
    with TickerProviderStateMixin {
  late final _aura = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat(reverse: true);
  late final _ringOuter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat();
  late final _ringMiddle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat();
  late final _ringInner = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();
  late final _core = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
  )..repeat();
  late final _dot = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  // Three keyframes matching the reference's `morph-core` — corner radii,
  // scale and rotation all interpolated together via the same 0..1 clock.
  static final _coreRadius = TweenSequence<BorderRadius?>([
    TweenSequenceItem(
      weight: 33,
      tween: BorderRadiusTween(
        begin: const BorderRadius.only(
          topLeft: Radius.elliptical(35, 35),
          topRight: Radius.elliptical(65, 35),
          bottomLeft: Radius.elliptical(35, 65),
          bottomRight: Radius.elliptical(65, 65),
        ),
        end: BorderRadius.circular(1000),
      ),
    ),
    TweenSequenceItem(
      weight: 33,
      tween: BorderRadiusTween(
        begin: BorderRadius.circular(1000),
        end: const BorderRadius.only(
          topLeft: Radius.elliptical(65, 65),
          topRight: Radius.elliptical(35, 65),
          bottomLeft: Radius.elliptical(65, 35),
          bottomRight: Radius.elliptical(35, 35),
        ),
      ),
    ),
    TweenSequenceItem(
      weight: 34,
      tween: BorderRadiusTween(
        begin: const BorderRadius.only(
          topLeft: Radius.elliptical(65, 65),
          topRight: Radius.elliptical(35, 65),
          bottomLeft: Radius.elliptical(65, 35),
          bottomRight: Radius.elliptical(35, 35),
        ),
        end: const BorderRadius.only(
          topLeft: Radius.elliptical(35, 35),
          topRight: Radius.elliptical(65, 35),
          bottomLeft: Radius.elliptical(35, 65),
          bottomRight: Radius.elliptical(65, 65),
        ),
      ),
    ),
  ]);
  static final _coreScale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.2), weight: 33),
    TweenSequenceItem(tween: Tween(begin: 1.2, end: 0.9), weight: 33),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1), weight: 34),
  ]);

  @override
  void dispose() {
    _aura.dispose();
    _ringOuter.dispose();
    _ringMiddle.dispose();
    _ringInner.dispose();
    _core.dispose();
    _dot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // `.loader-aura`: soft breathing halo behind everything.
              AnimatedBuilder(
                animation: _aura,
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(_aura.value);
                  return Opacity(
                    opacity: 0.4 + 0.4 * t,
                    child: Transform.scale(
                      scale: 1 + 0.1 * t,
                      child: Container(
                        width: widget.size * 1.6,
                        height: widget.size * 1.6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.primary.withValues(alpha: 0.1),
                              AppColors.primary.withValues(alpha: 0),
                            ],
                            stops: const [0, 0.7],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              _spinningRing(
                controller: _ringOuter,
                fraction: 1,
                color: AppColors.primary,
                sweep: 0.55,
              ),
              _spinningRing(
                controller: _ringMiddle,
                fraction: 0.75,
                color: AppColors.accent,
                sweep: 0.5,
                reverse: true,
                opacity: 0.8,
              ),
              _spinningRing(
                controller: _ringInner,
                fraction: 0.5,
                color: AppColors.warning,
                sweep: 0.6,
              ),
              // `.core` + `.core::after`: the morphing gradient blob with
              // its own pulsing white dot at the center.
              AnimatedBuilder(
                animation: _core,
                builder: (context, child) {
                  final radius = _coreRadius.transform(_core.value);
                  final scale = _coreScale.transform(_core.value);
                  return Transform.rotate(
                    angle: _core.value * 6.28318,
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: widget.size * 0.25,
                        height: widget.size * 0.25,
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.accent],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.6),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: AnimatedBuilder(
                          animation: _dot,
                          builder: (context, child) => Opacity(
                            opacity: (1 - _dot.value).clamp(0, 1),
                            child: Transform.scale(
                              scale: _dot.value * 2.5,
                              child: Container(
                                width: widget.size * 0.125,
                                height: widget.size * 0.125,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        if (widget.message != null) ...[
          const SizedBox(height: 12),
          _FadeInMessage(text: widget.message!),
        ],
      ],
    );

    if (!widget.overlay) return content;

    return PopScope(
      canPop: false,
      child: AbsorbPointer(
        child: Material(
          color: Colors.black.withValues(alpha: 0.35),
          child: Center(child: content),
        ),
      ),
    );
  }

  /// One `.ring`: a partial-sweep arc (matches the reference's
  /// two-transparent-sides border trick) spinning via [controller].
  Widget _spinningRing({
    required AnimationController controller,
    required double fraction,
    required Color color,
    required double sweep,
    bool reverse = false,
    double opacity = 1,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final turns = reverse ? -controller.value : controller.value;
        return Opacity(
          opacity: opacity,
          child: Transform.rotate(
            angle: turns * 6.28318,
            child: SizedBox(
              width: widget.size * fraction,
              height: widget.size * fraction,
              child: CustomPaint(
                painter: _RingPainter(color: color, sweepFraction: sweep),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.color, required this.sweepFraction});
  final Color color;
  final double sweepFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    final sweep = 6.28318 * sweepFraction;
    canvas.drawArc(rect.deflate(2), 0, sweep, false, paint);
    canvas.drawArc(rect.deflate(2), 3.14159, sweep, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.sweepFraction != sweepFraction;
}

class _FadeInMessage extends StatefulWidget {
  const _FadeInMessage({required this.text});
  final String text;

  @override
  State<_FadeInMessage> createState() => _FadeInMessageState();
}

class _FadeInMessageState extends State<_FadeInMessage>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 500))
        ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.15),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
        child: Text(
          widget.text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
