import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';

/// Profile -> "My Wallet" banner: brand-green card with two stacked, tilted
/// ₹100 notes on the right.
///
/// The notes are drawn in Flutter (no image asset) and are deliberately a
/// stylised "Taksh gift note", not a replica of a real banknote.
class WalletNoteBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String cta;
  final VoidCallback onTap;

  const WalletNoteBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final green = HomeDesign.brandGreen;
    final darker = Color.lerp(green, Colors.black, 0.28)!;

    return Container(
      height: 128,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: HomeDesign.cardRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [green, darker],
        ),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Soft decorative circles.
              Positioned(
                right: -30,
                top: -40,
                child: _circle(130, Colors.white.withOpacity(0.08)),
              ),
              Positioned(
                left: -24,
                bottom: -46,
                child: _circle(110, Colors.white.withOpacity(0.06)),
              ),
              // Stacked ₹100 notes.
              Positioned(
                right: 8,
                top: 22,
                child: Transform.rotate(
                  angle: 10 * math.pi / 180,
                  child: const _RupeeNote(width: 118, faded: true),
                ),
              ),
              Positioned(
                right: 22,
                top: 38,
                child: Transform.rotate(
                  angle: -8 * math.pi / 180,
                  child: const _RupeeNote(width: 124),
                ),
              ),
              // Text + CTA.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 150, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HomeDesign.headerStrong.copyWith(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HomeDesign.body.copyWith(
                        fontSize: 12.5,
                        color: Colors.white.withOpacity(0.88),
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              cta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeDesign.viewAll.copyWith(
                                fontSize: 12.5,
                                color: darker,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: darker,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// A stylised lavender ₹100 gift note.
class _RupeeNote extends StatelessWidget {
  final double width;
  final bool faded;

  const _RupeeNote({required this.width, this.faded = false});

  static const _lavender = Color(0xFFB9A6E0);
  static const _lavenderDark = Color(0xFF7E68B8);
  static const _ink = Color(0xFF3E2C78);

  @override
  Widget build(BuildContext context) {
    final height = width * 0.5;
    return Opacity(
      opacity: faded ? 0.75 : 1,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD9CCF3), _lavender, Color(0xFFC9B8EC)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(3),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _lavenderDark.withOpacity(0.7), width: 1),
          ),
          child: Stack(
            children: [
              // Fine guilloche-style lines.
              Positioned.fill(
                child: CustomPaint(painter: _NoteLinesPainter()),
              ),
              // Watermark medallion.
              Align(
                alignment: const Alignment(0.38, 0),
                child: Container(
                  width: height * 0.62,
                  height: height * 0.62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.35),
                    border: Border.all(
                      color: _lavenderDark.withOpacity(0.6),
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'T',
                    style: TextStyle(
                      fontSize: height * 0.3,
                      fontWeight: FontWeight.w900,
                      color: _ink.withOpacity(0.55),
                    ),
                  ),
                ),
              ),
              // Value, top-left.
              Positioned(
                left: 5,
                top: 2,
                child: Text(
                  '₹100',
                  style: TextStyle(
                    fontSize: height * 0.3,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                    height: 1.1,
                  ),
                ),
              ),
              // Brand, bottom-left.
              Positioned(
                left: 6,
                bottom: 3,
                child: Text(
                  'TAKSH GIFT',
                  style: TextStyle(
                    fontSize: height * 0.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: _ink.withOpacity(0.8),
                  ),
                ),
              ),
              // Value, bottom-right.
              Positioned(
                right: 5,
                bottom: 2,
                child: Text(
                  '100',
                  style: TextStyle(
                    fontSize: height * 0.18,
                    fontWeight: FontWeight.w900,
                    color: _ink.withOpacity(0.85),
                  ),
                ),
              ),
              // Security-thread stripe.
              Positioned(
                left: width * 0.3,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 2,
                  color: _lavenderDark.withOpacity(0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7E68B8).withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    for (var i = 0; i < 6; i++) {
      final path = Path();
      final y = size.height * (0.2 + i * 0.12);
      path.moveTo(0, y);
      for (double x = 0; x <= size.width; x += 4) {
        path.lineTo(x, y + math.sin(x / 7 + i) * 2.2);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
