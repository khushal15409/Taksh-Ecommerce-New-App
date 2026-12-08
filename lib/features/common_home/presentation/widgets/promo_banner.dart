import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Daily Essentials at Best Prices!" with three promises (offers, delivery,
/// quality) and the grocery basket. Drawn in the app, so the home keeps the
/// look of the design when the admin has set no top banner; admin banners
/// take its place when there are some.
class HomePromoBanner extends StatelessWidget {
  final VoidCallback onTap;

  const HomePromoBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
      child: Semantics(
        button: true,
        label: '${l10n.homePromoTitleLine1} ${l10n.homePromoTitleLine2}',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 156,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: HomeDesign.promoBanner,
              ),
              boxShadow: HomeDesign.softShadow,
            ),
            child: Stack(
              children: [
                // Soft green hill along the bottom edge.
                Positioned(
                  left: -40,
                  right: -40,
                  bottom: -70,
                  height: 110,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: HomeDesign.brandGreen.withValues(alpha: 0.10),
                      borderRadius: const BorderRadius.all(Radius.elliptical(400, 110)),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 132,
                  child: ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      colors: [Colors.transparent, Colors.black],
                      stops: [0, 0.18],
                    ).createShader(rect),
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      HomeDesign.shopHeroAsset,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 132, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(l10n.homePromoTitleLine1, style: HomeDesign.promoTitle),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.homePromoTitleLine2,
                          style: HomeDesign.promoTitle.copyWith(color: HomeDesign.orange),
                        ),
                      ),
                      const Spacer(),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _Promise(icon: Icons.local_offer_rounded, label: l10n.homePromoOffers)),
                            const _Divider(),
                            Expanded(child: _Promise(icon: Icons.local_shipping_rounded, label: l10n.homePromoDelivery)),
                            const _Divider(),
                            Expanded(child: _Promise(icon: Icons.verified_rounded, label: l10n.homePromoQuality)),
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
      ),
    );
  }
}

class _Promise extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Promise({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: HomeDesign.orange),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: HomeDesign.tileLabel.copyWith(fontSize: 10.5, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      color: HomeDesign.inkMuted.withValues(alpha: 0.35),
    );
  }
}
