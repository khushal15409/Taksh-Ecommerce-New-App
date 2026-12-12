import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/banner_carousel.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';

/// Light page background behind the white shadow cards of the Shops screens.
const Color kShopsPageBg = Color(0xFFF4F7F4);

/// The soft shadow of the Shops cards.
const List<BoxShadow> kShopsCardShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
];

/// Network image with a soft placeholder / error state (shops often have no photo).
class ShopImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  const ShopImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final fb = fallback ??
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [HomeDesign.brandGreenSoft, Color(0xFFF4FAEE)],
            ),
          ),
          child: Icon(Icons.storefront_rounded,
              color: HomeDesign.brandGreen, size: 34),
        );
    if (url == null || url!.isEmpty) return fb;
    return CachedNetworkImage(
      imageUrl: url!,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => fb,
      errorWidget: (_, __, ___) => fb,
    );
  }
}

/// Round-cornered logo tile: the shop photo, or its first letter.
class ShopLogo extends StatelessWidget {
  final Shop shop;
  final double size;

  const ShopLogo({super.key, required this.shop, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: HomeDesign.line),
        boxShadow: kShopsCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(size >= 48 ? 3 : 2),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: ShopImage(
          url: shop.logoUrl,
          fit: BoxFit.cover,
          fallback: Container(
            color: HomeDesign.brandGreenSoft,
            alignment: Alignment.center,
            child: Text(
              shop.initial,
              style: TextStyle(
                fontSize: size * 0.46,
                fontWeight: FontWeight.w900,
                color: HomeDesign.brandGreen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RatingChip extends StatelessWidget {
  final double rating;
  final int reviews;
  final double size;

  const RatingChip({
    super.key,
    required this.rating,
    required this.reviews,
    this.size = 13,
  });

  @override
  Widget build(BuildContext context) {
    if (reviews <= 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: HomeDesign.brandGreenSoft,
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        ),
        child: Text('New',
            style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w800,
                color: HomeDesign.brandGreen)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: HomeDesign.brandGreen,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: size + 3, color: Colors.white),
          const SizedBox(width: 2),
          Text(rating.toStringAsFixed(1),
              style: TextStyle(
                  fontSize: size,
                  fontWeight: FontWeight.w900,
                  color: Colors.white)),
          const SizedBox(width: 3),
          Text('($reviews)',
              style: TextStyle(
                  fontSize: size - 1,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.85))),
        ],
      ),
    );
  }
}

/// The small "Closed" pill a closed shop's card shows (the server's [label],
/// else "Closed").
class ShopClosedTag extends StatelessWidget {
  final String? label;

  const ShopClosedTag({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.storefront_outlined, size: 13, color: Color(0xFFC62828)),
          const SizedBox(width: 3),
          Text(
            (label == null || label!.isEmpty) ? 'Closed' : label!,
            style: HomeDesign.tag.copyWith(fontSize: 11, color: const Color(0xFFC62828)),
          ),
        ],
      ),
    );
  }
}

/// A shop in the "Shops" list: cover photo with the logo on it, name, tagline,
/// rating / place, and a strip of product pictures with the product count.
class ShopListCard extends StatelessWidget {
  final Shop shop;

  const ShopListCard({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    final previews = shop.previewImages.take(3).toList();
    return GestureDetector(
      onTap: () => context.push(AppRoutes.shopDetails(shop.id)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: HomeDesign.cardRadius,
          border: Border.all(color: HomeDesign.line),
          boxShadow: kShopsCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo / photo in a rounded tinted box.
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: HomeDesign.tint(shop.id),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HomeDesign.line),
                    boxShadow: HomeDesign.softShadow,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ShopImage(url: shop.coverUrl ?? shop.logoUrl),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0x33000000)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 5,
                        bottom: 5,
                        child: ShopLogo(shop: shop, size: 30),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              shop.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeDesign.headerStrong
                                  .copyWith(fontSize: 16, color: HomeDesign.ink),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded,
                              size: 16, color: Color(0xFF1E88E5)),
                        ],
                      ),
                      if (shop.tagline.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Row(
                            children: [
                              Icon(Icons.sell_outlined,
                                  size: 13, color: HomeDesign.brandGreen),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  shop.tagline,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: HomeDesign.caption,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (!shop.isOpen) ShopClosedTag(label: shop.tag),
                          RatingChip(
                              rating: shop.rating,
                              reviews: shop.reviewsCount,
                              size: 12),
                          if (shop.distanceKm != null || shop.location != null)
                            Container(
                              constraints:
                                  const BoxConstraints(maxWidth: 170),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: shop.quickAvailable
                                    ? HomeDesign.quickTagBg
                                    : HomeDesign.standardTagBg,
                                borderRadius: BorderRadius.circular(
                                    HomeDesign.radiusPill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                      shop.quickAvailable
                                          ? Icons.bolt_rounded
                                          : Icons.location_on_outlined,
                                      size: 13,
                                      color: shop.quickAvailable
                                          ? HomeDesign.brandGreen
                                          : HomeDesign.inkSoft),
                                  const SizedBox(width: 2),
                                  Flexible(
                                    child: Text(
                                      [
                                        if (shop.distanceKm != null)
                                          '${shop.distanceKm!.toStringAsFixed(shop.distanceKm! < 10 ? 1 : 0)} km',
                                        if (shop.location != null)
                                          shop.location!,
                                      ].join(' · '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: HomeDesign.tag.copyWith(
                                        fontSize: 11,
                                        color: shop.quickAvailable
                                            ? HomeDesign.quickTagInk
                                            : HomeDesign.standardTagInk,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.chevron_right_rounded,
                      size: 20, color: HomeDesign.brandGreen),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, thickness: 1, color: HomeDesign.line),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final url in previews) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: HomeDesign.tint(previews.indexOf(url)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HomeDesign.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    padding: const EdgeInsets.all(3),
                    child: ShopImage(
                        url: url,
                        fit: BoxFit.contain,
                        fallback: const SizedBox.shrink()),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: HomeDesign.brandGreenSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HomeDesign.searchBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shopping_bag_outlined,
                            size: 15, color: HomeDesign.brandGreen),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${shop.productsCount} Products',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.viewAll.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: HomeDesign.brandGreenDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Discover Top Shops on Taksh" banner (background art is an asset).
class ShopsBanner extends StatelessWidget {
  final VoidCallback? onTap;
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final double height;

  const ShopsBanner({
    super.key,
    this.onTap,
    this.title = 'Top Shops\non Taksh',
    this.subtitle = 'Shop from leading brands,\nlocal stores & trusted sellers',
    this.buttonLabel,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          color: Color(0xFFFFF7F0),
          borderRadius: HomeDesign.cardRadius,
          border: Border.fromBorderSide(BorderSide(color: Color(0x33FB7208))),
          boxShadow: kShopsCardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/shops/shops_banner_light.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, __, ___) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: HomeDesign.shopTile,
                  ),
                ),
              ),
            ),
            // Light wash on the left only, so the title stays crisp; the
            // (already light) bag art on the right shows in full colour.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xCCFFF7F0), Color(0x00FFF7F0)],
                  stops: [0.35, 0.7],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 150, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Discover',
                      style: TextStyle(
                          color: HomeDesign.orangeDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w800)),
                  Text(title,
                      style: const TextStyle(
                          color: HomeDesign.ink,
                          fontSize: 24,
                          height: 1.05,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: const TextStyle(
                          color: HomeDesign.inkSoft, fontSize: 11, height: 1.25)),
                  if (buttonLabel != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(HomeDesign.radiusPill),
                        border: Border.all(
                            color: HomeDesign.brandGreen.withOpacity(0.25)),
                      ),
                      child: Text('$buttonLabel  →',
                          style: TextStyle(
                              color: HomeDesign.brandGreenDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The banner block of the Shops screen. Shows the banners the admin added
/// (Banners > Shops tab) as a slider; until they load, or when there are none,
/// the built-in "Discover Top Shops" banner is shown so the screen never has a gap.
class ShopBanners extends StatefulWidget {
  const ShopBanners({super.key});

  @override
  State<ShopBanners> createState() => _ShopBannersState();
}

class _ShopBannersState extends State<ShopBanners> {
  List<BannerModel> _banners = const [];

  @override
  void initState() {
    super.initState();
    ShopsApi().getBanners().then((list) {
      if (mounted && list.isNotEmpty) setState(() => _banners = list);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_banners.isEmpty) return const ShopsBanner();
    return ClipRRect(
      borderRadius: HomeDesign.cardRadius,
      child: BannerCarousel(banners: _banners, horizontalPadding: 0),
    );
  }
}

/// Little round back button used by the Shops screens.
class ShopBackButton extends StatelessWidget {
  const ShopBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.canPop() ? context.pop() : context.go(AppRoutes.home),
      borderRadius: BorderRadius.circular(12),
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Icon(Icons.arrow_back_rounded, size: 24, color: HomeDesign.ink),
      ),
    );
  }
}

/// Selectable chip (All / categories).
class ShopChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  const ShopChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? HomeDesign.brandGreen : Colors.white,
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
          border: Border.all(
            color: selected ? HomeDesign.brandGreen : HomeDesign.line,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                      color: Color(0x330E7A32),
                      blurRadius: 10,
                      offset: Offset(0, 3)),
                ]
              : HomeDesign.softShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 18,
                  color: selected ? Colors.white : HomeDesign.brandGreen),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: HomeDesign.tileLabel.copyWith(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                color: selected ? Colors.white : HomeDesign.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill-shaped category chip (icon or picture, then the label) for the Shops chip row.
class ShopCategoryTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? imageUrl;
  final bool selected;
  final VoidCallback onTap;

  const ShopCategoryTile({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.imageUrl,
  });

  /// A fitting icon from the category name.
  static IconData iconFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('grocer') || n.contains('kirana') || n.contains('food')) {
      return Icons.shopping_basket_outlined;
    }
    if (n.contains('fashion') || n.contains('cloth') || n.contains('wear') && !n.contains('foot')) {
      return Icons.checkroom_rounded;
    }
    if (n.contains('foot') || n.contains('shoe')) return Icons.hiking_rounded;
    if (n.contains('electr') || n.contains('mobile') || n.contains('appliance')) {
      return Icons.devices_rounded;
    }
    if (n.contains('home') || n.contains('kitchen') || n.contains('furnit')) {
      return Icons.kitchen_rounded;
    }
    if (n.contains('beauty') || n.contains('cosmetic') || n.contains('personal')) {
      return Icons.face_retouching_natural_rounded;
    }
    if (n.contains('jewel')) return Icons.diamond_outlined;
    if (n.contains('toy') || n.contains('baby') || n.contains('kid')) {
      return Icons.toys_outlined;
    }
    if (n.contains('book') || n.contains('station')) return Icons.menu_book_rounded;
    if (n.contains('sport') || n.contains('fitness')) return Icons.sports_basketball_rounded;
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        decoration: BoxDecoration(
          color: selected ? HomeDesign.brandGreen : Colors.white,
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
          border: Border.all(
            color: selected ? HomeDesign.brandGreen : HomeDesign.line,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                      color: Color(0x330E7A32),
                      blurRadius: 10,
                      offset: Offset(0, 3)),
                ]
              : HomeDesign.softShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? Colors.white : HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Colors.white : HomeDesign.searchBorder,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? ShopImage(
                      url: imageUrl,
                      width: 28,
                      height: 28,
                      fallback: Icon(icon, size: 16, color: HomeDesign.brandGreen),
                    )
                  : Icon(icon, size: 16, color: HomeDesign.brandGreen),
            ),
            const SizedBox(width: 7),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeDesign.tileLabel.copyWith(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  color: selected ? Colors.white : HomeDesign.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
