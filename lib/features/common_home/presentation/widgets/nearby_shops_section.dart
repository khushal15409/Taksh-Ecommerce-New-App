import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_section_header.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';
import 'package:taksh_e_commerce/features/shops/presentation/widgets/shop_widgets.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Recommended Shops": nearest shops first (with a location), each with its
/// distance and rating. Reloads when [location] changes; hidden when empty.
class NearbyShopsSection extends StatefulWidget {
  final CatalogLocation location;

  const NearbyShopsSection({super.key, required this.location});

  @override
  State<NearbyShopsSection> createState() => _NearbyShopsSectionState();
}

class _NearbyShopsSectionState extends State<NearbyShopsSection> {
  List<Shop> _shops = const [];
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant NearbyShopsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location.key != widget.location.key) _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    final loc = widget.location;
    try {
      final page = await ShopsApi().getShops(
        limit: 8,
        sort: loc.hasCoordinates ? 'nearest' : 'popular',
        latitude: loc.latitude,
        longitude: loc.longitude,
        pincode: loc.pincode,
      );
      if (!mounted || request != _request) return;
      setState(() => _shops = page.shops);
    } catch (_) {
      if (mounted && request == _request) setState(() => _shops = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_shops.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: HomeDesign.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeSectionHeader(
            title: AppLocalizations.of(context)!.homeRecommendedShops,
            onViewAll: () => context.push(AppRoutes.shops),
          ),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
              itemCount: _shops.length,
              separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
              itemBuilder: (context, i) => ShopCardCompact(
                shop: _shops[i],
                onTap: () => context.push(AppRoutes.shopDetails(_shops[i].id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shop card of the home: picture, name, what it sells, rating, distance.
class ShopCardCompact extends StatelessWidget {
  final Shop shop;
  final VoidCallback onTap;

  const ShopCardCompact({super.key, required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cover = shop.coverUrl ?? shop.logoUrl;
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Colors.white,
      borderRadius: HomeDesign.cardRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: HomeDesign.cardRadius,
        child: Ink(
          width: 268,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: HomeDesign.cardRadius,
            border: Border.all(color: HomeDesign.line),
            boxShadow: HomeDesign.softShadow,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 92,
                  height: 76,
                  child: cover != null
                      ? CachedNetworkImage(
                          imageUrl: cover,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Center(child: ShopLogo(shop: shop, size: 52)),
                        )
                      : Center(child: ShopLogo(shop: shop, size: 52)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(shop.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: HomeDesign.productName.copyWith(fontSize: 14.5, fontWeight: FontWeight.w800)),
                    if (shop.tagline.isNotEmpty)
                      Text(shop.tagline, maxLines: 1, overflow: TextOverflow.ellipsis, style: HomeDesign.caption),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 15, color: HomeDesign.starYellow),
                        const SizedBox(width: 2),
                        Text(shop.rating > 0 ? shop.rating.toStringAsFixed(1) : '–',
                            style: HomeDesign.caption.copyWith(color: HomeDesign.ink, fontWeight: FontWeight.w800)),
                        if (shop.reviewsCount > 0)
                          Text(' (${shop.reviewsCount})', style: HomeDesign.caption),
                      ],
                    ),
                    if (shop.distanceKm != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(shop.quickAvailable ? Icons.bolt_rounded : Icons.near_me_outlined,
                              size: 13, color: shop.quickAvailable ? HomeDesign.quickTagInk : HomeDesign.inkMuted),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              l10n.homeShopDistance(shop.distanceKm!.toStringAsFixed(1)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HomeDesign.caption.copyWith(
                                color: shop.quickAvailable ? HomeDesign.quickTagInk : HomeDesign.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
