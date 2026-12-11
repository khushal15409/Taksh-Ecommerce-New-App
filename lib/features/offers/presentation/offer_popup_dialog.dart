import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/features/offers/data/offer_popup_api.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Colours and artwork of one of the 5 popup designs.
class _OfferTheme {
  final List<Color> gradient;
  final Color accent; // button text, code
  final Color highlightBg;
  final Color highlightFg;
  final Color glow;

  const _OfferTheme({
    required this.gradient,
    required this.accent,
    required this.highlightBg,
    required this.highlightFg,
    required this.glow,
  });

  static _OfferTheme of(String key) {
    switch (key) {
      case 'first_order_discount':
        return const _OfferTheme(
          gradient: [Color(0xFFFFD36B), Color(0xFFF2A516), Color(0xFFC77800)],
          accent: Color(0xFFB26B00),
          highlightBg: Colors.white,
          highlightFg: Color(0xFFB26B00),
          glow: Color(0xFFFFE9A8),
        );
      case 'weekend_special':
        return const _OfferTheme(
          gradient: [Color(0xFFB15CFF), Color(0xFF7B2FF7), Color(0xFF4A00E0)],
          accent: Color(0xFF5B21B6),
          highlightBg: Color(0xFFFFE066),
          highlightFg: Color(0xFF2D1B69),
          glow: Color(0xFFD9B8FF),
        );
      case 'free_delivery_above':
        return const _OfferTheme(
          gradient: [Color(0xFF3DD598), Color(0xFF1FA971), Color(0xFF0B7A4B)],
          accent: Color(0xFF0B7A4B),
          highlightBg: Color(0xFFFFE066),
          highlightFg: Color(0xFF0B3D2A),
          glow: Color(0xFFB8F5D8),
        );
      case 'refer_friend':
        return const _OfferTheme(
          gradient: [Color(0xFF8E2DE2), Color(0xFF5B4CF0), Color(0xFF2575FC)],
          accent: Color(0xFF3B3FD8),
          highlightBg: Color(0xFFFFD43B),
          highlightFg: Color(0xFF1E1B4B),
          glow: Color(0xFFC7D2FE),
        );
      case 'first_month_free_delivery':
      default:
        return const _OfferTheme(
          gradient: [Color(0xFFFFA24C), Color(0xFFFF6A2B), Color(0xFFE53935)],
          accent: Color(0xFFE53935),
          highlightBg: Color(0xFFFFE066),
          highlightFg: Color(0xFF7A1D12),
          glow: Color(0xFFFFD1B8),
        );
    }
  }
}

/// The offer popup: a glassy gradient card with the Taksh logo, a drawn illustration
/// for the theme, the admin's texts, a code to copy, and one button.
class OfferPopupDialog extends StatelessWidget {
  final OfferPopupData offer;

  /// Called with the button action (shop / cart / refer / coupons / wallet / none)
  /// after the popup has closed.
  final ValueChanged<String> onAction;

  const OfferPopupDialog({super.key, required this.offer, required this.onAction});

  /// Shows the popup. Resolves when it is closed.
  static Future<void> show(
    BuildContext context,
    OfferPopupData offer, {
    required ValueChanged<String> onAction,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withOpacity(0.55),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, _, __) => OfferPopupDialog(offer: offer, onAction: onAction),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4 * anim.value, sigmaY: 4 * anim.value),
          child: FadeTransition(
            opacity: anim,
            child: ScaleTransition(scale: Tween<double>(begin: 0.85, end: 1).animate(curved), child: child),
          ),
        );
      },
    );
  }

  void _close(BuildContext context, String action) {
    Navigator.of(context).pop();
    onAction(action);
  }

  @override
  Widget build(BuildContext context) {
    final t = _OfferTheme.of(offer.theme);
    final l10n = AppLocalizations.of(context);
    final width = math.min(MediaQuery.of(context).size.width - 48, 340.0);

    return SafeArea(
      child: Center(
        child: Material(
          type: MaterialType.transparency,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width,
              maxHeight: MediaQuery.of(context).size.height * 0.86,
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: t.gradient,
                ),
                border: Border.all(color: Colors.white.withOpacity(0.45), width: 1.4),
                boxShadow: [
                  BoxShadow(color: t.gradient.last.withOpacity(0.45), blurRadius: 36, offset: const Offset(0, 18)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Stack(
                  children: [
                    // Glass shine and soft bubbles.
                    Positioned(top: -60, left: -40, child: _bubble(170, Colors.white.withOpacity(0.18))),
                    Positioned(bottom: -70, right: -50, child: _bubble(200, Colors.white.withOpacity(0.12))),
                    Positioned(top: 120, right: -30, child: _bubble(80, t.glow.withOpacity(0.25))),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [Colors.white.withOpacity(0.16), Colors.white.withOpacity(0)],
                          ),
                        ),
                      ),
                    ),
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _Logo(),
                          if (offer.badgeText != null) ...[
                            const SizedBox(height: 12),
                            _Badge(text: offer.badgeText!),
                          ],
                          const SizedBox(height: 14),
                          SizedBox(width: 230, height: 132, child: _Illustration(theme: offer.theme, t: t)),
                          const SizedBox(height: 12),
                          Text(
                            offer.headline,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.08,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                              shadows: [Shadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2))],
                            ),
                          ),
                          if (offer.highlight != null) ...[
                            const SizedBox(height: 8),
                            Transform.rotate(
                              angle: -0.025,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: t.highlightBg,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 4))],
                                ),
                                child: Text(
                                  offer.highlight!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: t.highlightFg, fontSize: 19, fontWeight: FontWeight.w900),
                                ),
                              ),
                            ),
                          ],
                          if (offer.subtitle != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              offer.subtitle!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white.withOpacity(0.95), fontSize: 13.5, height: 1.35, fontWeight: FontWeight.w500),
                            ),
                          ],
                          if (offer.couponCode != null) ...[
                            const SizedBox(height: 12),
                            _CodeChip(code: offer.couponCode!, hint: l10n?.offerTapToCopy ?? 'Tap to copy', copied: l10n?.offerCodeCopied ?? 'Code copied'),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: t.accent,
                                elevation: 6,
                                shadowColor: Colors.black.withOpacity(0.25),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => _close(context, offer.ctaAction),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      offer.ctaLabel ?? 'Shop Now',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                            ),
                          ),
                          if (offer.note != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              offer.note!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Semantics(
                        button: true,
                        label: l10n?.offerClose ?? 'Close',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _close(context, 'none'),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.25),
                              border: Border.all(color: Colors.white.withOpacity(0.6)),
                            ),
                            child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _bubble(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Image.asset(
        HomeDesign.logoAsset,
        height: 22,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Text(
          'Taksh',
          style: TextStyle(color: Color(0xFF1FA971), fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
      ),
      child: Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1),
      ),
    );
  }
}

class _CodeChip extends StatelessWidget {
  final String code;
  final String hint;
  final String copied;

  const _CodeChip({required this.code, required this.hint, required this.copied});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        AppToast.success(context, copied, message: code);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  code,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.copy_rounded, color: Colors.white, size: 16),
              ],
            ),
            Text(hint, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

/// The drawn artwork of each design (no image files needed).
class _Illustration extends StatelessWidget {
  final String theme;
  final _OfferTheme t;

  const _Illustration({required this.theme, required this.t});

  @override
  Widget build(BuildContext context) {
    switch (theme) {
      case 'first_order_discount':
        return _glowStack(
          main: const Icon(Icons.card_giftcard_rounded, size: 76, color: Colors.white),
          decorations: [
            _float(left: 18, top: 10, child: _tag('%', const Color(0xFFE53935))),
            _float(right: 22, top: 18, child: const Icon(Icons.auto_awesome, color: Colors.white, size: 26)),
            _float(right: 40, bottom: 8, child: const Icon(Icons.star_rounded, color: Color(0xFFFFF3C4), size: 22)),
          ],
        );
      case 'weekend_special':
        return Stack(
          alignment: Alignment.center,
          children: [
            _glow(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.rotate(angle: -0.12, child: _calendar('SAT', t.gradient.last)),
                const SizedBox(width: 10),
                Transform.rotate(angle: 0.12, child: _calendar('SUN', const Color(0xFFE53935))),
              ],
            ),
            _float(left: 16, top: 6, child: const Icon(Icons.auto_awesome, color: Color(0xFFFFE066), size: 24)),
            _float(right: 16, bottom: 4, child: _tag('₹', const Color(0xFFFFB020))),
          ],
        );
      case 'free_delivery_above':
        return _glowStack(
          main: const Icon(Icons.local_shipping_rounded, size: 78, color: Colors.white),
          decorations: [
            _float(left: 14, bottom: 10, child: _box(34)),
            _float(left: 44, bottom: 4, child: _box(26)),
            _float(right: 18, top: 10, child: const Icon(Icons.bolt_rounded, color: Color(0xFFFFE066), size: 30)),
          ],
        );
      case 'refer_friend':
        return Stack(
          alignment: Alignment.center,
          children: [
            _glow(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _phone(Icons.person_rounded, -0.1),
                const SizedBox(width: 8),
                const Icon(Icons.sync_alt_rounded, color: Colors.white, size: 26),
                const SizedBox(width: 8),
                _phone(Icons.person_add_alt_1_rounded, 0.1),
              ],
            ),
            _float(left: 8, top: 4, child: _coin(26)),
            _float(right: 10, top: 14, child: _coin(20)),
            _float(right: 34, bottom: 0, child: _coin(24)),
          ],
        );
      case 'first_month_free_delivery':
      default:
        return _glowStack(
          main: const Icon(Icons.delivery_dining_rounded, size: 82, color: Colors.white),
          decorations: [
            _float(right: 10, top: 8, child: _tag('FREE', const Color(0xFF1FA971))),
            _float(left: 18, bottom: 22, child: Icon(Icons.speed_rounded, color: Colors.white.withOpacity(0.7), size: 26)),
            _float(left: 26, top: 12, child: const Icon(Icons.auto_awesome, color: Color(0xFFFFE066), size: 22)),
          ],
        );
    }
  }

  Widget _glow() => Container(
        width: 124,
        height: 124,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [t.glow.withOpacity(0.75), t.glow.withOpacity(0)]),
        ),
      );

  Widget _glowStack({required Widget main, required List<Widget> decorations}) => Stack(
        alignment: Alignment.center,
        children: [
          _glow(),
          // A glass disc behind the artwork.
          Container(
            width: 122,
            height: 122,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.16),
              border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.2),
            ),
            alignment: Alignment.center,
            child: main,
          ),
          ...decorations,
        ],
      );

  static Widget _float({double? left, double? right, double? top, double? bottom, required Widget child}) =>
      Positioned(left: left, right: right, top: top, bottom: bottom, child: child);

  static Widget _tag(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
      );

  static Widget _calendar(String day, Color head) => Container(
        width: 74,
        height: 84,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 6))],
        ),
        child: Column(
          children: [
            Container(
              height: 26,
              decoration: BoxDecoration(
                color: head,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 2; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Text(day, style: TextStyle(color: head, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 0.5)),
              ),
            ),
          ],
        ),
      );

  static Widget _box(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFD8A266),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFB07A3E), width: 1.5),
        ),
        child: Center(child: Container(width: size * 0.18, height: size, color: const Color(0xFFB07A3E))),
      );

  Widget _phone(IconData person, double angle) => Transform.rotate(
        angle: angle,
        child: Container(
          width: 56,
          height: 96,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1B4B),
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 6))],
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [t.glow, Colors.white],
              ),
            ),
            child: Icon(person, color: t.accent, size: 30),
          ),
        ),
      );

  static Widget _coin(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xFFFFE27A), Color(0xFFF5A300)]),
          border: Border.all(color: const Color(0xFFFFF3C4), width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Center(
          child: Text('₹', style: TextStyle(color: const Color(0xFF8A5A00), fontWeight: FontWeight.w900, fontSize: size * 0.55)),
        ),
      );
}
