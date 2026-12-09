import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/money_format.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product.dart';

/// Compact product card widget for displaying similar products
///
/// Used in horizontal scrollable lists on the product details page, in the
/// dashboard's product-card style: tinted picture box, discount pill, name,
/// brand and price.
class SimilarProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final double width;
  final double height;

  const SimilarProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.width = 140,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(14));
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: HomeDesign.line),
              boxShadow: HomeDesign.softShadow,
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product image with discount badge
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: HomeDesign.tint(product.id),
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: _buildProductImage(),
                        ),
                        if (product.hasDiscount && product.discountLabel != null)
                          Positioned(
                            top: 5,
                            left: 5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: HomeDesign.discountRed,
                                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                              ),
                              child: Text(
                                product.discountLabel!,
                                style: HomeDesign.badge.copyWith(fontSize: 9),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Product info
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: HomeDesign.productName.copyWith(fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (product.brand != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            product.brand!.name,
                            style: HomeDesign.caption.copyWith(fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const Spacer(),
                        _buildPriceRow(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    final imageUrl = product.primaryImageUrl;
    const fallback = Center(
      child: Icon(Icons.image_not_supported_rounded, size: 30, color: HomeDesign.inkMuted),
    );

    if (imageUrl == null || imageUrl.isEmpty) return fallback;

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.contain,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: HomeDesign.brandGreen),
      ),
      errorWidget: (context, url, error) => fallback,
    );
  }

  Widget _buildPriceRow() {
    final hasDiscount = product.hasDiscount;
    final salePrice = product.salePrice;
    final originalPrice = product.originalPrice;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        // Sale price (or original if no sale)
        Text(
          '₹${formatRupees(salePrice ?? originalPrice ?? 0)}',
          style: HomeDesign.price.copyWith(fontSize: 14),
        ),
        // Original price (crossed out)
        if (hasDiscount && originalPrice != null) ...[
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '₹${formatRupees(originalPrice)}',
              style: HomeDesign.mrp.copyWith(fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}
