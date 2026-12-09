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

class _BannerCard extends StatelessWidget {
  final FestivalInfo festival;

  const _BannerCard({required this.festival});

  @override
  Widget build(BuildContext context) {
    final style = festival.style;
    const radius = BorderRadius.all(Radius.circular(22));
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Semantics(
      container: true,
      label: '${festival.greeting}. ${festival.message}',
      child: Container(
        height: 132,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: style.banner,
          ),
          boxShadow: [
            BoxShadow(
              color: style.banner.first.withValues(alpha: 0.30),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Soft rings for depth.
              Positioned(
                right: -40,
                top: -50,
                child: _Ring(size: 170, color: Colors.white.withValues(alpha: 0.10)),
              ),
              Positioned(
                left: -30,
                bottom: -46,
                child: _Ring(size: 110, color: Colors.white.withValues(alpha: 0.08)),
              ),
              if (!reduceMotion && festival.animation != FestivalAnimation.off)
                FestivalParticles(style: style, density: style.density),
              // Hanging decoration along the top edge.
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 30,
                child: CustomPaint(painter: FestivalBuntingPainter(style: style)),
              ),
              Positioned(
                right: 6,
                bottom: 4,
                width: 116,
                height: 112,
                child: SvgPicture.asset(
                  style.illustration,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 28, 128, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (festival.name.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          festival.name,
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
                        shadows: [Shadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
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
            ],
          ),
        ),
      ),
    );
  }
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

  FestivalBuntingPainter({required this.style});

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

    for (var i = 0; i < count; i++) {
      final x = gap * (i + 0.5);
      final y = yAt(x);
      final color = colors[i % colors.length];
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
          paint.color = color.withValues(alpha: 0.30);
          canvas.drawCircle(Offset(x, y + 9), 7.5, paint);
          paint.color = color;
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
    }
  }

  @override
  bool shouldRepaint(covariant FestivalBuntingPainter oldDelegate) => oldDelegate.style.key != style.key;
}
