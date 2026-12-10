import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:taksh_e_commerce/core/festival/festival_catalog.dart';
import 'package:taksh_e_commerce/core/festival/festival_controller.dart';
import 'package:taksh_e_commerce/core/festival/festival_particles.dart';

/// App-wide festival layer (in the MaterialApp builder): the festival animation over
/// every screen when the admin chose "Every screen".
///
/// The tree shape never changes (the app always sits at the same place under a
/// Stack), so switching a festival on or off keeps every screen's state. The
/// animation ignores touches, so taps always reach the app.
class FestivalLayer extends StatelessWidget {
  final Widget? child;

  const FestivalLayer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child ?? const SizedBox.shrink(),
        Positioned.fill(
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: FestivalController.instance,
              builder: (context, _) {
                final festival = FestivalController.instance.active;
                if (festival == null || festival.animation != FestivalAnimation.everywhere) {
                  return const SizedBox.shrink();
                }
                return FestivalParticles(key: ValueKey(festival.key), style: festival.style);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Festival backdrop of the home screen, behind its content: a soft wash in the
/// festival's colour at the top, and the animation when the admin chose
/// "Home screen only". Nothing when no festival is on.
class FestivalHomeBackdrop extends StatelessWidget {
  const FestivalHomeBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: FestivalController.instance,
        builder: (context, _) {
          final festival = FestivalController.instance.active;
          if (festival == null) return const SizedBox.shrink();
          return Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: 320,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        festival.style.accent.withValues(alpha: 0.16),
                        festival.style.accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              if (festival.animation == FestivalAnimation.home)
                FestivalParticles(key: ValueKey(festival.key), style: festival.style),
            ],
          );
        },
      ),
    );
  }
}

/// The festival greeting card of the home screen: hanging toran / lights, the
/// greeting and line from the admin, and the festival's illustration. Takes no
/// space when no festival is on.
class FestivalHomeBanner extends StatelessWidget {
  final EdgeInsetsGeometry padding;

  const FestivalHomeBanner({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 14),
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalController.instance,
      builder: (context, _) {
        final festival = FestivalController.instance.active;
        if (festival == null) return const SizedBox.shrink();
        return Padding(
          padding: padding,
          child: _BannerCard(festival: festival),
        );
      },
    );
  }
}

/// The banner itself, alive like a GIF: the illustration floats and sways over a
/// pulsing glow, a band of light sweeps across, sparkles twinkle, the toran
/// swings and its lights blink, and the texts slide in. One controller drives it
/// all; with reduced motion everything stands still.
class _BannerCard extends StatefulWidget {
  final FestivalInfo festival;

  const _BannerCard({required this.festival});

  @override
  State<_BannerCard> createState() => _BannerCardState();
}

class _BannerCardState extends State<_BannerCard> with TickerProviderStateMixin {
  /// Loops every 6 s; every effect below is a function of its value.
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  /// Plays once when the banner appears (texts slide in, picture pops).
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _BannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
    // Another festival: play the entrance again.
    if (oldWidget.festival.key != widget.festival.key && !_still) {
      _intro.forward(from: 0);
    }
  }

  /// Still when the phone asks for reduced motion or the admin chose "No animation".
  void _sync() {
    _still = (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        widget.festival.animation == FestivalAnimation.off;
    if (_still) {
      _loop.stop();
      _loop.value = 0.5;
      _intro.value = 1;
    } else {
      if (!_loop.isAnimating) _loop.repeat();
      if (_intro.value == 0 && !_intro.isAnimating) _intro.forward();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final festival = widget.festival;
    final style = festival.style;
    const radius = BorderRadius.all(Radius.circular(22));
    final animate = !_still && festival.animation != FestivalAnimation.off;

    return Semantics(
      container: true,
      label: '${festival.greeting}. ${festival.message}',
      child: Container(
        height: 138,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: style.banner,
          ),
          boxShadow: [
            BoxShadow(
              color: style.banner.first.withValues(alpha: 0.32),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Slowly drifting rings for depth.
              AnimatedBuilder(
                animation: _loop,
                builder: (context, _) {
                  final t = _loop.value * 2 * math.pi;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        right: -40 + math.sin(t) * 10,
                        top: -50 + math.cos(t) * 6,
                        child: _Ring(size: 170, color: Colors.white.withValues(alpha: 0.10)),
                      ),
                      Positioned(
                        left: -30 + math.cos(t) * 8,
                        bottom: -46 + math.sin(t) * 6,
                        child: _Ring(size: 110, color: Colors.white.withValues(alpha: 0.08)),
                      ),
                    ],
                  );
                },
              ),
              if (animate) FestivalParticles(style: style, density: style.density),
              // Pulsing glow behind the picture.
              Positioned(
                right: -6,
                bottom: -10,
                width: 150,
                height: 150,
                child: AnimatedBuilder(
                  animation: _loop,
                  builder: (context, _) {
                    final pulse = 0.5 + 0.5 * math.sin(_loop.value * 4 * math.pi);
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.18 + 0.16 * pulse),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // The illustration: pops in, then floats, sways and breathes.
              Positioned(
                right: 6,
                bottom: 2,
                width: 118,
                height: 116,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_loop, _intro]),
                  builder: (context, child) {
                    final t = _loop.value * 2 * math.pi;
                    final intro = Curves.elasticOut.transform(_intro.value.clamp(0.0, 1.0));
                    return Transform.translate(
                      offset: Offset(0, math.sin(t * 2) * 4),
                      child: Transform.rotate(
                        angle: math.sin(t) * 0.06,
                        child: Transform.scale(
                          scale: (0.4 + 0.6 * intro) * (1 + 0.03 * math.sin(t * 3)),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: SvgPicture.asset(
                    style.illustration,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              // Twinkling sparkles around the picture and the text.
              AnimatedBuilder(
                animation: _loop,
                builder: (context, _) => CustomPaint(painter: _SparklePainter(_loop.value)),
              ),
              // A band of light sweeping across now and then.
              AnimatedBuilder(
                animation: _loop,
                builder: (context, _) {
                  // Sweeps during the first 30% of each loop, rests after.
                  final p = (_loop.value / 0.3).clamp(0.0, 1.0);
                  if (p >= 1) return const SizedBox.shrink();
                  return FractionalTranslation(
                    translation: Offset(-1.2 + 2.4 * p, 0),
                    child: Transform.rotate(
                      angle: 0.35,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.22),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                            stops: const [0.35, 0.5, 0.65],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              // Hanging decoration along the top edge: swings, lights blink.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 32,
                child: CustomPaint(painter: FestivalBuntingPainter(style: style, time: _loop)),
              ),
              // Texts slide in from the left.
              AnimatedBuilder(
                animation: _intro,
                builder: (context, child) {
                  final v = Curves.easeOutCubic.transform(_intro.value);
                  return Opacity(
                    opacity: v,
                    child: Transform.translate(offset: Offset(-24 * (1 - v), 0), child: child),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 30, 130, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (festival.name.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            '✨ ${festival.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        festival.greeting,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          shadows: [Shadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2))],
                        ),
                      ),
                      if (festival.message.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          festival.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ],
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
}

/// Four-point sparkles at fixed spots of the banner, each growing and fading in
/// turn ([t] is the loop position 0..1).
class _SparklePainter extends CustomPainter {
  final double t;

  _SparklePainter(this.t);

  static const _spots = <(double, double, double, double)>[
    // x, y (share of the size), size, phase
    (0.62, 0.30, 7.0, 0.0),
    (0.93, 0.26, 6.0, 0.25),
    (0.70, 0.80, 5.0, 0.5),
    (0.97, 0.72, 5.5, 0.75),
    (0.48, 0.18, 4.0, 0.6),
    (0.40, 0.86, 4.0, 0.1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    for (final (x, y, s, phase) in _spots) {
      final v = math.sin(((t * 2 + phase) % 1.0) * math.pi);
      if (v <= 0.02) continue;
      final c = Offset(x * size.width, y * size.height);
      final r = s * v;
      final path = Path()
        ..moveTo(c.dx, c.dy - r * 1.6)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r * 1.6, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r * 1.6)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r * 1.6, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r * 1.6)
        ..close();
      paint.color = Colors.white.withValues(alpha: 0.9 * v);
      canvas.drawPath(path, paint);
      paint.color = Colors.white.withValues(alpha: 0.25 * v);
      canvas.drawCircle(c, r * 1.2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => oldDelegate.t != t;
}

class _Ring extends StatelessWidget {
  final double size;
  final Color color;

  const _Ring({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

/// Toran / flags / fairy lights hanging from a sagging string across the width.
class FestivalBuntingPainter extends CustomPainter {
  final FestivalStyle style;

  /// Loop position 0..1 that swings the decoration and blinks the lights;
  /// null draws it still.
  final Animation<double>? time;

  FestivalBuntingPainter({required this.style, this.time}) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const sag = 7.0;
    const top = 3.0;
    double yAt(double x) {
      final t = x / size.width;
      return top + sag * 4 * t * (1 - t);
    }

    final string = Path()..moveTo(0, top);
    string.quadraticBezierTo(size.width / 2, top + sag * 2, size.width, top);
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = style.bunting == BuntingKind.bulbs ? const Color(0xFF1F2937) : const Color(0xCCFFFFFF);
    canvas.drawPath(string, paint);

    final colors = style.buntingColors;
    final step = switch (style.bunting) {
      BuntingKind.flags => 22.0,
      BuntingKind.bulbs => 20.0,
      BuntingKind.marigold => 18.0,
      BuntingKind.leaves => 16.0,
    };
    final count = math.max(2, (size.width / step).floor());
    final gap = size.width / count;
    paint.style = PaintingStyle.fill;

    final t = (time?.value ?? 0) * 2 * math.pi;
    for (var i = 0; i < count; i++) {
      final x = gap * (i + 0.5);
      final y = yAt(x);
      final color = colors[i % colors.length];
      // Each piece swings a little around where it hangs.
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(time == null ? 0 : math.sin(t * 2 + i * 0.8) * 0.12);
      canvas.translate(-x, -y);
      switch (style.bunting) {
        case BuntingKind.flags:
          final flag = Path()
            ..moveTo(x - 7, y)
            ..lineTo(x + 7, y)
            ..lineTo(x, y + 15)
            ..close();
          paint.color = color;
          canvas.drawPath(flag, paint);
        case BuntingKind.bulbs:
          paint.color = const Color(0xFF374151);
          canvas.drawRect(Rect.fromCenter(center: Offset(x, y + 2.5), width: 3.4, height: 4), paint);
          // Lights blink in a running wave.
          final glow = time == null ? 1.0 : 0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * 3 - i * 0.9));
          paint.color = color.withValues(alpha: 0.38 * glow);
          canvas.drawCircle(Offset(x, y + 9), 8.5, paint);
          paint.color = Color.lerp(color.withValues(alpha: 0.55), color, glow)!;
          canvas.drawOval(Rect.fromCenter(center: Offset(x, y + 9), width: 7, height: 10), paint);
          paint.color = const Color(0x99FFFFFF);
          canvas.drawCircle(Offset(x - 1.4, y + 7.4), 1.3, paint);
        case BuntingKind.marigold:
          // Short flower strings, alternately longer.
          final drops = i.isEven ? 3 : 2;
          for (var k = 0; k < drops; k++) {
            paint.color = colors[(i + k) % colors.length];
            canvas.drawCircle(Offset(x, y + 4 + k * 7.0), 3.8, paint);
          }
        case BuntingKind.leaves:
          final leaf = Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 6, y + 8, x, y + 17)
            ..quadraticBezierTo(x - 6, y + 8, x, y)
            ..close();
          paint.color = color;
          canvas.drawPath(leaf, paint);
          if (i.isEven) {
            paint.color = const Color(0xFFF97316);
            canvas.drawCircle(Offset(x + gap / 2, yAt(x + gap / 2) + 3), 3, paint);
          }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant FestivalBuntingPainter oldDelegate) =>
      oldDelegate.style.key != style.key || oldDelegate.time != time;
}
