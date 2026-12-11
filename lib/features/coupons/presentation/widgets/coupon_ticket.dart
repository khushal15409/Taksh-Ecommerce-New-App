import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/coupons/data/my_coupons_api.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// One coupon drawn as a ticket: a coloured stub with the discount, a torn
/// (dashed, notched) edge, then the title, conditions, code and validity.
///
/// - Active: brand colours, a Copy button.
/// - Upcoming: blue, "Starts …".
/// - Used / expired: grey and faded, with a USED / EXPIRED stamp.
class CouponTicket extends StatelessWidget {
  final MyCoupon coupon;
  final VoidCallback? onCopy;

  const CouponTicket({super.key, required this.coupon, this.onCopy});

  static const double _stubWidth = 98;
  static const double _notch = 9;

  static const ColorFilter _grey = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  List<Color> get _stubColors {
    switch (coupon.status) {
      case CouponStatus.active:
        return [HomeDesign.ctaLight, HomeDesign.brandGreen];
      case CouponStatus.upcoming:
        return const [Color(0xFF7B93FF), Color(0xFF4A5BD8)];
      case CouponStatus.used:
      case CouponStatus.expired:
        return const [Color(0xFFB7BCC2), Color(0xFF8A9096)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = _stubColors;
    final accent = colors.last;

    Widget ticket = PhysicalShape(
      clipper: const _TicketClipper(stubWidth: _stubWidth, notch: _notch),
      color: Colors.white,
      elevation: coupon.isPast ? 1 : 4,
      shadowColor: accent.withValues(alpha: 0.35),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Stub(coupon: coupon, colors: colors, width: _stubWidth),
            CustomPaint(
              size: const Size(1, double.infinity),
              painter: _DashedLinePainter(color: accent.withValues(alpha: 0.45), inset: _notch + 3),
            ),
            Expanded(child: _Body(coupon: coupon, accent: accent, onCopy: onCopy)),
          ],
        ),
      ),
    );

    if (coupon.isPast) {
      ticket = Stack(
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: 0.72,
            child: ColorFiltered(colorFilter: _grey, child: ticket),
          ),
          Positioned(
            right: 14,
            top: 10,
            child: _Stamp(
              text: coupon.status == CouponStatus.used
                  ? l10n.couponUsedStamp
                  : l10n.couponExpiredStamp,
              color: coupon.status == CouponStatus.used
                  ? const Color(0xFF2E7D5B)
                  : const Color(0xFFD64545),
            ),
          ),
        ],
      );
    }

    return Semantics(
      label: '${coupon.amountText} ${l10n.couponOff}, ${coupon.code}',
      child: ticket,
    );
  }
}

/// Left part: the discount in big type.
class _Stub extends StatelessWidget {
  final MyCoupon coupon;
  final List<Color> colors;
  final double width;

  const _Stub({required this.coupon, required this.colors, required this.width});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          // Soft rings for depth.
          Positioned(
            left: -26,
            bottom: -30,
            child: _Ring(size: 74, color: Colors.white.withValues(alpha: 0.12)),
          ),
          Positioned(
            right: -18,
            top: -22,
            child: _Ring(size: 54, color: Colors.white.withValues(alpha: 0.10)),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  coupon.isPercentage ? Icons.percent_rounded : Icons.currency_rupee_rounded,
                  color: Colors.white.withValues(alpha: 0.85),
                  size: 16,
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    coupon.amountText,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.couponOff,
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ],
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
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 10),
      ),
    );
  }
}

/// Right part: title, conditions, code (+ Copy) and validity.
class _Body extends StatelessWidget {
  final MyCoupon coupon;
  final Color accent;
  final VoidCallback? onCopy;

  const _Body({required this.coupon, required this.accent, this.onCopy});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = coupon;
    final title = c.description ?? l10n.couponDefaultTitle('${c.amountText} ${l10n.couponOff}');

    final conditions = <String>[
      c.minCartValue > 0
          ? l10n.couponMinOrder(MyCoupon.plainAmount(c.minCartValue))
          : l10n.couponNoMinOrder,
      if (c.isPercentage && c.maxDiscount != null && c.maxDiscount! > 0)
        l10n.couponUpTo(MyCoupon.plainAmount(c.maxDiscount!)),
    ];

    final validity = _validity(l10n, c);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (c.isPersonal && !c.isPast) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E0),
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 11, color: Color(0xFFE08600)),
                  const SizedBox(width: 3),
                  Text(
                    l10n.couponForYou,
                    style: const TextStyle(
                      color: Color(0xFFB56A00),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
          ],
          Padding(
            // Room for the stamp on past coupons.
            padding: EdgeInsets.only(right: c.isPast ? 64 : 0),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: HomeDesign.ink,
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            conditions.join(' • '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: HomeDesign.inkMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Flexible(child: _CodeBox(code: c.code, accent: accent)),
              if (c.isActive && onCopy != null) ...[
                const SizedBox(width: 8),
                _CopyButton(accent: accent, label: l10n.couponCopy, onTap: onCopy!),
              ],
            ],
          ),
          if (validity != null) ...[
            const SizedBox(height: 9),
            Row(
              children: [
                Icon(
                  validity.urgent ? Icons.local_fire_department_rounded : Icons.schedule_rounded,
                  size: 13,
                  color: validity.urgent ? const Color(0xFFD64545) : HomeDesign.inkMuted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    validity.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: validity.urgent ? const Color(0xFFD64545) : HomeDesign.inkMuted,
                      fontSize: 11,
                      fontWeight: validity.urgent ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static ({String text, bool urgent})? _validity(AppLocalizations l10n, MyCoupon c) {
    final fmt = DateFormat('d MMM yyyy');
    final now = DateTime.now();
    switch (c.status) {
      case CouponStatus.upcoming:
        return c.startAt == null ? null : (text: l10n.couponStartsOn(fmt.format(c.startAt!)), urgent: false);
      case CouponStatus.expired:
        return c.endAt == null ? null : (text: l10n.couponExpiredOn(fmt.format(c.endAt!)), urgent: false);
      case CouponStatus.used:
        return null;
      case CouponStatus.active:
        final end = c.endAt;
        if (end == null) return (text: l10n.couponNoExpiry, urgent: false);
        final today = DateTime(now.year, now.month, now.day);
        final endDay = DateTime(end.year, end.month, end.day);
        final days = endDay.difference(today).inDays;
        if (days <= 0) return (text: l10n.couponExpiresToday, urgent: true);
        if (days <= 3) return (text: l10n.couponExpiresInDays('$days'), urgent: true);
        return (text: l10n.couponValidTill(fmt.format(end)), urgent: false);
    }
  }
}

class _CodeBox extends StatelessWidget {
  final String code;
  final Color accent;

  const _CodeBox({required this.code, required this.accent});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: accent.withValues(alpha: 0.7), radius: 9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(9),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            code,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              color: accent,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  final Color accent;
  final String label;
  final VoidCallback onTap;

  const _CopyButton({required this.accent, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.copy_rounded, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rubber stamp on used / expired coupons.
class _Stamp extends StatelessWidget {
  final String text;
  final Color color;

  const _Stamp({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -math.pi / 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(6),
          color: Colors.white.withValues(alpha: 0.85),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

/// Ticket outline: rounded card with half-circle notches where the stub meets the body.
class _TicketClipper extends CustomClipper<Path> {
  final double stubWidth;
  final double notch;

  const _TicketClipper({required this.stubWidth, required this.notch});

  @override
  Path getClip(Size size) {
    final card = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)));
    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset(stubWidth, 0), radius: notch))
      ..addOval(Rect.fromCircle(center: Offset(stubWidth, size.height), radius: notch));
    return Path.combine(PathOperation.difference, card, holes);
  }

  @override
  bool shouldReclip(covariant _TicketClipper old) =>
      old.stubWidth != stubWidth || old.notch != notch;
}

/// The torn edge between stub and body.
class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double inset;

  const _DashedLinePainter({required this.color, required this.inset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    const dash = 5.0, gap = 4.0;
    var y = inset;
    while (y < size.height - inset) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, math.min(y + dash, size.height - inset)), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) => old.color != color || old.inset != inset;
}

/// Dashed rounded border around the code.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    const dash = 4.0, gap = 3.0;
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color || old.radius != radius;
}
