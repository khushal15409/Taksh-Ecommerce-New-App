import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';
import 'package:taksh_e_commerce/features/shops/presentation/widgets/shop_widgets.dart';

/// Home strip: "Popular Shops on Taksh" with a View All link. Lists only the
/// shops that deliver to the selected address, and reloads when it changes.
/// Hides itself while loading, on any error and when there are no shops, so
/// the home never shows a broken block.
class PopularShopsSection extends StatefulWidget {
  const PopularShopsSection({super.key});

  @override
  State<PopularShopsSection> createState() => _PopularShopsSectionState();
}

class _PopularShopsSectionState extends State<PopularShopsSection> {
  List<Shop> _shops = const [];

  /// Key of the location the list was loaded for (null: not loaded yet).
  String? _loadedKey;
  int _request = 0;

  void _onLocation(CatalogLocation location) {
    if (location.key == _loadedKey) return;
    _loadedKey = location.key;
    _load(location);
  }

  Future<void> _load(CatalogLocation location) async {
    final request = ++_request;
    try {
      final res = await ShopsApi().getShops(
        limit: 8,
        latitude: location.latitude,
        longitude: location.longitude,
        pincode: location.pincode,
      );
      if (!mounted || request != _request) return;
      setState(() => _shops = res.shops);
    } catch (_) {
      // Hidden rather than showing shops of another place.
      if (mounted && request == _request) setState(() => _shops = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CatalogLocationListener(onChanged: _onLocation, child: _strip(context));
  }

  Widget _strip(BuildContext context) {
    if (_shops.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Popular Shops on Taksh',
                      style: HomeDesign.sectionTitle.copyWith(fontSize: 17)),
                ),
                GestureDetector(
                  onTap: () => context.push(AppRoutes.shops),
                  child: Text('View All  →',
                      style: HomeDesign.viewAll.copyWith(fontSize: 13)),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: _shops.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final s = _shops[i];
                return GestureDetector(
                  onTap: () => context.push(AppRoutes.shopDetails(s.id)),
                  child: Container(
                    width: 92,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, 0.55],
                        colors: [HomeDesign.tint(i), Colors.white],
                      ),
                      borderRadius: HomeDesign.cardRadius,
                      border: Border.all(color: HomeDesign.line),
                      boxShadow: kShopsCardShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShopLogo(shop: s, size: 48),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(s.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: HomeDesign.productName
                                  .copyWith(fontSize: 12.5, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(height: 2),
                        if (s.isOpen)
                          RatingChip(
                              rating: s.rating, reviews: s.reviewsCount, size: 11)
                        else
                          ShopClosedTag(label: s.tag),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
