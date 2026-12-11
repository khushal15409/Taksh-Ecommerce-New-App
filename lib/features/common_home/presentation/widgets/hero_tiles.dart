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
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Text on the left ~60%, picture on the right ~48% (the overlap is
            // faded out), so the words never sit on the picture's subject.
            final w = constraints.maxWidth;
            final textWidth = w * 0.6;
            final artWidth = w * 0.48;
            return Container(
              height: 118,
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
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: artWidth,
                    child: ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [Colors.transparent, Colors.black],
                        stops: [0, 0.3],
                      ).createShader(rect),
                      blendMode: BlendMode.dstIn,
                      child: Image.asset(
                        art,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        filterQuality: FilterQuality.medium,
                        excludeFromSemantics: true,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 11, 0, 11),
                    child: SizedBox(
                      width: textWidth - 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(title, style: HomeDesign.heroTitle.copyWith(color: titleColor, fontSize: 21)),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.heroBody.copyWith(fontSize: 10.5, height: 1.2, color: HomeDesign.ink),
                          ),
                          const Spacer(),
                          Container(
                            width: 34,
                            height: 22,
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
                            child: const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
