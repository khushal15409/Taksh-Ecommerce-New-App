import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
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
/// rating / place and the product-count box.
class ShopListCard extends StatelessWidget {
  final Shop shop;

  const ShopListCard({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.shopDetails(shop.id)),
      child: Container(
        height: 132,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: 118,
              height: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ShopImage(url: shop.coverUrl ?? shop.logoUrl),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: ShopLogo(shop: shop, size: 52),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            shop.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded,
                            size: 17, color: Color(0xFF1E88E5)),
                      ],
                    ),
                    if (shop.tagline.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        shop.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5, color: Colors.black54),
                      ),
                    ],
                    const SizedBox(height: 6),
                    RatingChip(rating: shop.rating, reviews: shop.reviewsCount),
                    if (shop.location != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: Colors.black45),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              shop.location!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              width: 62,
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: kShopAccentSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${shop.productsCount}',
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: kShopAccentDark)),
                  const Text('Products',
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Orange "Discover Top Shops on Taksh" banner (drawn, no image file needed).
class ShopsBanner extends StatelessWidget {
  final VoidCallback? onTap;
  final String title;
  final String subtitle;
  final String? buttonLabel;

  const ShopsBanner({
    super.key,
    this.onTap,
    this.title = 'Top Shops\non Taksh',
    this.subtitle = 'Shop from leading brands,\nlocal stores & trusted sellers',
    this.buttonLabel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF9A3D), Color(0xFFF26A0E), Color(0xFFE8590C)],
          ),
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
          children: [
            Positioned(
              right: -24,
              top: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.10),
                ),
              ),
            ),
            Positioned(
              right: 62,
              bottom: -34,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 14,
              child: Transform.rotate(
                angle: -0.12,
                child: const Icon(Icons.shopping_bag_rounded,
                    size: 84, color: Color(0xFF2F9E5B)),
              ),
            ),
            Positioned(
              right: 62,
              bottom: 6,
              child: Transform.rotate(
                angle: 0.12,
                child: Icon(Icons.shopping_bag_rounded,
                    size: 64, color: Colors.white.withOpacity(0.92)),
              ),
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
                          fontSize: 23,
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
