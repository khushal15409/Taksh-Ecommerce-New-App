import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/banner_carousel.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';

const Color kShopAccent = Color(0xFFF26A0E);
const Color kShopAccentDark = Color(0xFFD94F00);
const Color kShopAccentSoft = Color(0xFFFFF1E4);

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
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFE3CC), Color(0xFFFFF4E8)],
            ),
          ),
          child: const Icon(Icons.storefront_rounded,
              color: kShopAccent, size: 34),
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
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(2),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: ShopImage(
          url: shop.logoUrl,
          fit: BoxFit.cover,
          fallback: Container(
            color: kShopAccentSoft,
            alignment: Alignment.center,
            child: Text(
              shop.initial,
              style: TextStyle(
                fontSize: size * 0.46,
                fontWeight: FontWeight.w900,
                color: kShopAccent,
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
      return Text('New',
          style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w700,
              color: AppColors.secondaryGreen));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 4, color: const Color(0xFFFFB300)),
        const SizedBox(width: 2),
        Text(rating.toStringAsFixed(1),
            style: TextStyle(fontSize: size, fontWeight: FontWeight.w800)),
        const SizedBox(width: 3),
        Text('($reviews)',
            style: TextStyle(fontSize: size - 1, color: Colors.black54)),
      ],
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 148,
          child: Row(
            children: [
              SizedBox(
                width: 112,
                height: double.infinity,
                child: ShopImage(url: shop.coverUrl ?? shop.logoUrl),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ShopLogo(shop: shop, size: 40),
                          const SizedBox(width: 8),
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
                                        style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    const Icon(Icons.verified_rounded,
                                        size: 16, color: Color(0xFF1E88E5)),
                                  ],
                                ),
                                if (shop.tagline.isNotEmpty)
                                  Text(
                                    shop.tagline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 11.5, color: Colors.black54),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: kShopAccent),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          RatingChip(
                              rating: shop.rating,
                              reviews: shop.reviewsCount,
                              size: 12),
                          if (shop.distanceKm != null || shop.location != null) ...[
                            const SizedBox(width: 8),
                            Icon(
                                shop.quickAvailable
                                    ? Icons.bolt_rounded
                                    : Icons.location_on_outlined,
                                size: 13,
                                color: shop.quickAvailable
                                    ? const Color(0xFF0E7A32)
                                    : Colors.black45),
                            Expanded(
                              child: Text(
                                [
                                  if (shop.distanceKm != null)
                                    '${shop.distanceKm!.toStringAsFixed(shop.distanceKm! < 10 ? 1 : 0)} km',
                                  if (shop.location != null) shop.location!,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11.5, color: Colors.black54),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          for (final url in previews) ...[
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF6F1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: Colors.black.withOpacity(0.05)),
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
                              decoration: BoxDecoration(
                                color: kShopAccentSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${shop.productsCount} Products',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: kShopAccentDark),
                              ),
                            ),
                          ),
                        ],
                      ),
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

/// Orange "Discover Top Shops on Taksh" banner (background art is an asset).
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
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: kShopAccent.withOpacity(0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/shops/shops_banner.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              errorBuilder: (_, __, ___) => Container(color: kShopAccent),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 150, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Discover',
                      style: TextStyle(
                          color: Color(0xFFFFE6C9),
                          fontSize: 15,
                          fontWeight: FontWeight.w800)),
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.05,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11, height: 1.25)),
                  if (buttonLabel != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('$buttonLabel  →',
                          style: const TextStyle(
                              color: kShopAccentDark,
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
      borderRadius: BorderRadius.circular(22),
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
        child: Icon(Icons.arrow_back_rounded, size: 24),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kShopAccentSoft : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? kShopAccent : Colors.black.withOpacity(0.08),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: selected ? kShopAccent : Colors.black54),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? kShopAccentDark : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Square-ish category tile (icon above the label) for the Shops chip row.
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
        width: 78,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kShopAccentSoft : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? kShopAccent : Colors.black.withOpacity(0.06),
            width: selected ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageUrl != null && imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ShopImage(
                  url: imageUrl,
                  width: 34,
                  height: 34,
                  fallback: Icon(icon, size: 26, color: kShopAccent),
                ),
              )
            else
              Icon(icon, size: 26, color: kShopAccent),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.15,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? kShopAccentDark : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
