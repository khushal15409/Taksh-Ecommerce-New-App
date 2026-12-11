import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:taksh_e_commerce/core/festival/festival_catalog.dart';

/// The festival's animation (snow, kites, sparks...) painted over its area.
///
/// Purely decorative: it ignores touches, takes the size it is given, repaints on
/// its own layer at about 30 frames a second and shows nothing when the phone
/// asks for reduced motion.
class FestivalParticles extends StatefulWidget {
  final FestivalStyle style;

  /// Pieces for a full phone screen; smaller areas get proportionally fewer.
  final int? density;

  const FestivalParticles({super.key, required this.style, this.density});

  @override
  State<FestivalParticles> createState() => _FestivalParticlesState();
}

class _FestivalParticlesState extends State<FestivalParticles> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  Duration _lastPaint = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    // ~30 fps is smooth for drifting pieces and half the work of 60.
    if (elapsed - _lastPaint < const Duration(milliseconds: 33)) return;
    _lastPaint = elapsed;
    _time.value = elapsed.inMicroseconds / 1e6;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return const SizedBox.expand();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ParticlePainter(
            style: widget.style,
            density: widget.density ?? widget.style.density,
            time: _time,
          ),
        ),
      ),
    );
  }
}

/// One flying piece. Every value is fixed at start; its position is worked out
/// from the time alone, so nothing is stored or updated per frame.
class _Piece {
  final FestivalParticle kind;
  final Color color;
  final double x; // 0..1 across
  final double y; // 0..1 start offset
  final double size;
  final double speed; // screen heights per second
  final double sway; // px
  final double swayRate;
  final double phase;
  final double spin;

  const _Piece({
    required this.kind,
    required this.color,
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.sway,
    required this.swayRate,
    required this.phase,
    required this.spin,
  });
}

class _ParticlePainter extends CustomPainter {
  final FestivalStyle style;
  final int density;
  final ValueNotifier<double> time;
  final List<_Piece> _pieces;

  _ParticlePainter({required this.style, required this.density, required this.time})
      : _pieces = _make(style, density),
        super(repaint: time);

  static List<_Piece> _make(FestivalStyle style, int density) {
    final rnd = math.Random(style.key.hashCode);
    final pieces = <_Piece>[];
    final count = density.clamp(1, 40);
    for (var i = 0; i < count; i++) {
      final kind = style.particles[i % style.particles.length];
      final color = style.particleColors[rnd.nextInt(style.particleColors.length)];
      double r(double a, double b) => a + rnd.nextDouble() * (b - a);
      final (size, speed) = switch (kind) {
        FestivalParticle.snow => (r(2.2, 5.2), r(0.05, 0.11)),
        FestivalParticle.kite => (r(14, 22), r(0.018, 0.035)),
        FestivalParticle.spark => (r(1.8, 3.6), r(0.05, 0.1)),
        FestivalParticle.confetti => (r(4, 7.5), r(0.06, 0.11)),
        FestivalParticle.powder => (r(26, 52), r(0.012, 0.025)),
        FestivalParticle.heart => (r(7, 13), r(0.035, 0.07)),
        FestivalParticle.star => (r(3, 6.5), 0.0),
        FestivalParticle.petal => (r(4.5, 8), r(0.045, 0.085)),
      };
      pieces.add(_Piece(
        kind: kind,
        color: color,
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        size: size,
        speed: speed,
        sway: kind == FestivalParticle.kite ? r(18, 40) : r(6, 24),
        swayRate: r(0.4, 1.2),
        phase: r(0, math.pi * 2),
        spin: r(-2.2, 2.2),
      ));
    }
    return pieces;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = time.value;
    // Fewer pieces on small areas (a banner) than on a whole screen.
    final areaShare = ((size.width * size.height) / (390 * 800)).clamp(0.25, 1.4);
    final shown = (_pieces.length * areaShare).round().clamp(1, _pieces.length);
    const margin = 40.0;
    final paint = Paint()..isAntiAlias = true;

    for (var i = 0; i < shown; i++) {
      final p = _pieces[i];
      final travel = size.height + margin * 2;
      final progress = (p.y + t * p.speed) % 1.0;
      final swayX = math.sin(t * p.swayRate + p.phase) * p.sway;
      final x = p.x * size.width + swayX;

      switch (p.kind) {
        case FestivalParticle.snow:
          final y = progress * travel - margin;
          _snow(canvas, paint, Offset(x, y), p);
        case FestivalParticle.confetti:
          final y = progress * travel - margin;
          _confetti(canvas, paint, Offset(x, y), p, t);
        case FestivalParticle.petal:
          final y = progress * travel - margin;
          _petal(canvas, paint, Offset(x, y), p, t);
        case FestivalParticle.spark:
          final y = size.height + margin - progress * travel;
          // Sparks fade as they rise.
          final fade = (1 - progress).clamp(0.0, 1.0);
          _spark(canvas, paint, Offset(x, y), p, fade);
        case FestivalParticle.heart:
          final y = size.height + margin - progress * travel;
          _heart(canvas, paint, Offset(x, y), p, t);
        case FestivalParticle.kite:
          final y = size.height + margin * 2 - progress * (travel + margin * 2);
          _kite(canvas, paint, Offset(x, y), p, t);
        case FestivalParticle.powder:
          final y = size.height + margin - progress * travel;
          _powder(canvas, paint, Offset(x, y), p);
        case FestivalParticle.star:
          // Stars stay where they are (upper part) and twinkle.
          final y = (p.y * 0.75) * size.height;
          final glow = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * (1.2 + p.swayRate) + p.phase));
          _star(canvas, paint, Offset(p.x * size.width, y), p, glow);
      }
    }
  }

  void _snow(Canvas canvas, Paint paint, Offset c, _Piece p) {
    // A thin blue rim keeps white snow visible on light pages.
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0x5593C5FD);
    canvas.drawCircle(c, p.size + 1.2, paint);
    paint.color = p.color;
    canvas.drawCircle(c, p.size, paint);
    if (p.size > 4.2) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xCC93C5FD);
      for (var k = 0; k < 3; k++) {
        final a = k * math.pi / 3;
        final d = Offset(math.cos(a), math.sin(a)) * (p.size + 3);
        canvas.drawLine(c - d, c + d, paint);
      }
    }
  }

  void _confetti(Canvas canvas, Paint paint, Offset c, _Piece p, double t) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * p.spin + p.phase);
    // Flip effect: the width shrinks and grows as it tumbles.
    final w = p.size * (0.35 + 0.65 * math.cos(t * p.spin * 1.7 + p.phase).abs());
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: p.size * 0.55), const Radius.circular(1.2)),
      paint,
    );
    canvas.restore();
  }

  void _petal(Canvas canvas, Paint paint, Offset c, _Piece p, double t) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * p.spin * 0.7 + p.phase);
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.92);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: p.size * 0.62, height: p.size), paint);
    paint.color = const Color(0x55FFFFFF);
    canvas.drawOval(Rect.fromCenter(center: Offset(0, -p.size * 0.15), width: p.size * 0.22, height: p.size * 0.4), paint);
    canvas.restore();
  }

  void _spark(Canvas canvas, Paint paint, Offset c, _Piece p, double fade) {
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.22 * fade);
    canvas.drawCircle(c, p.size * 3, paint);
    paint.color = p.color.withValues(alpha: 0.95 * fade);
    canvas.drawCircle(c, p.size, paint);
    paint.color = const Color(0xFFFFFFFF).withValues(alpha: 0.9 * fade);
    canvas.drawCircle(c, p.size * 0.45, paint);
  }

  void _heart(Canvas canvas, Paint paint, Offset c, _Piece p, double t) {
    final s = p.size;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.sin(t * p.swayRate + p.phase) * 0.25);
    final path = Path()
      ..moveTo(0, s * 0.35)
      ..cubicTo(-s * 0.9, -s * 0.2, -s * 0.5, -s * 0.95, 0, -s * 0.45)
      ..cubicTo(s * 0.5, -s * 0.95, s * 0.9, -s * 0.2, 0, s * 0.35)
      ..close();
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.85);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _kite(Canvas canvas, Paint paint, Offset c, _Piece p, double t) {
    final s = p.size;
    final tilt = math.sin(t * p.swayRate * 1.3 + p.phase) * 0.35;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(tilt);
    final body = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.72, 0)
      ..lineTo(0, s * 1.05)
      ..lineTo(-s * 0.72, 0)
      ..close();
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.92);
    canvas.drawPath(body, paint);
    // Lighter top-right quarter.
    final quarter = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.72, 0)
      ..lineTo(0, 0)
      ..close();
    paint.color = const Color(0x66FFFFFF);
    canvas.drawPath(quarter, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x99334155);
    canvas.drawLine(Offset(0, -s), Offset(0, s * 1.05), paint);
    canvas.drawLine(Offset(-s * 0.72, 0), Offset(s * 0.72, 0), paint);
    // Wavy tail.
    final tail = Path()..moveTo(0, s * 1.05);
    for (var k = 1; k <= 4; k++) {
      final wave = math.sin(t * 4 + k + p.phase) * 4;
      tail.lineTo(wave, s * 1.05 + k * s * 0.32);
    }
    paint
      ..strokeWidth = 1.3
      ..color = p.color.withValues(alpha: 0.8);
    canvas.drawPath(tail, paint);
    canvas.restore();
  }

  void _powder(Canvas canvas, Paint paint, Offset c, _Piece p) {
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.10);
    canvas.drawCircle(c, p.size, paint);
    paint.color = p.color.withValues(alpha: 0.14);
    canvas.drawCircle(c + Offset(p.size * 0.25, -p.size * 0.1), p.size * 0.6, paint);
  }

  void _star(Canvas canvas, Paint paint, Offset c, _Piece p, double glow) {
    final s = p.size * (0.8 + 0.35 * glow);
    final path = Path();
    for (var k = 0; k < 8; k++) {
      final r = k.isEven ? s : s * 0.32;
      final a = -math.pi / 2 + k * math.pi / 4;
      final point = c + Offset(math.cos(a), math.sin(a)) * r;
      if (k == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    paint
      ..style = PaintingStyle.fill
      ..color = p.color.withValues(alpha: 0.25 * glow);
    canvas.drawCircle(c, s * 1.4, paint);
    paint.color = p.color.withValues(alpha: 0.95 * glow);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
      oldDelegate.style.key != style.key || oldDelegate.density != density;
}
