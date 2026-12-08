import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// The two entry cards under the search bar: Services (green) and Shop (orange).
class HeroTiles extends StatelessWidget {
  final VoidCallback onServices;
  final VoidCallback onShop;

  const HeroTiles({super.key, required this.onServices, required this.onShop});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
      child: Row(
        children: [
          Expanded(
            child: _HeroTile(
              title: l10n.homeServicesTitle,
              body: l10n.homeServicesBody,
              titleColor: HomeDesign.heroInk,
              buttonColor: HomeDesign.brandGreenDark,
              gradient: HomeDesign.servicesTile,
              art: HomeDesign.servicesHeroAsset,
              onTap: onServices,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _HeroTile(
              title: l10n.homeShopTitle,
              body: l10n.homeShopBody,
              titleColor: HomeDesign.orangeDark,
              buttonColor: HomeDesign.orange,
              gradient: HomeDesign.shopTile,
              art: HomeDesign.shopHeroAsset,
              onTap: onShop,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroTile extends StatelessWidget {
  final String title;
  final String body;
  final Color titleColor;
  final Color buttonColor;
  final List<Color> gradient;
  final String art;
  final VoidCallback onTap;

  const _HeroTile({
    required this.title,
    required this.body,
    required this.titleColor,
    required this.buttonColor,
    required this.gradient,
    required this.art,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: HomeDesign.cardRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            boxShadow: HomeDesign.softShadow,
          ),
          child: Stack(
            children: [
              // Picture on the right, faded into the card on its left edge. The
              // assets are 312x372 px, the same shape as this slot (126x150),
              // so nothing of the subject is cropped.
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 126,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [Colors.transparent, Colors.black],
                    stops: [0, 0.16],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Image.asset(
                    art,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 0, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(title, style: HomeDesign.heroTitle.copyWith(color: titleColor, fontSize: 27)),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 100,
                      child: Text(
                        body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.heroBody.copyWith(fontSize: 12, color: HomeDesign.ink),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 42,
                      height: 28,
                      decoration: BoxDecoration(
                        color: buttonColor,
                        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                        boxShadow: [
                          BoxShadow(
                            color: buttonColor.withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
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
}
