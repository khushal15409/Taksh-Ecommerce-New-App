import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/money_format.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product.dart';

/// Soft shadow of the card.
const List<BoxShadow> _cardShadow = [
  BoxShadow(color: Color(0x12000000), blurRadius: 14, offset: Offset(0, 5)),
];

/// Pale wash behind the product picture.
const Color _imageWash = Color(0xFFF6F8F6);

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
    // Height budget (parent: 140 x 214, default 200): the picture box takes 3/5
    // of the inner height, the info block 2/5 (>= 75dp), which holds a 2-line
    // name (~29), brand (~14), price (~19) and 6dp top padding.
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
              color: Colors.white,
              borderRadius: radius,
              border: Border.all(color: HomeDesign.line),
              boxShadow: _cardShadow,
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
                    decoration: const BoxDecoration(
                      color: _imageWash,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
                          child: _buildProductImage(),
                        ),
                        if (product.hasDiscount && product.discountLabel != null)
                          Positioned(
                            top: 0,
                            left: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [HomeDesign.orange, HomeDesign.orangeDark],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                              ),
                              child: Text(
                                product.discountLabel!,
                                style: HomeDesign.badge.copyWith(fontSize: 9, letterSpacing: 0.2),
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
      placeholder: (context, url) => Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: HomeDesign.brandGreen),
      ),
      errorWidget: (context, url, error) => fallback,
    );
  }

  Widget _buildPriceRow() {
    final hasDiscount = product.hasDiscount;
    final salePrice = product.salePrice;
    final originalPrice = product.originalPrice;

    // Scales down on narrow (3-per-row) cards instead of overflowing.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          // Sale price (or original if no sale)
          Text(
            '₹${formatRupees(salePrice ?? originalPrice ?? 0)}',
            style: HomeDesign.price.copyWith(fontSize: 14.5),
          ),
          // Original price (crossed out)
          if (hasDiscount && originalPrice != null) ...[
            const SizedBox(width: 4),
            Text(
              '₹${formatRupees(originalPrice)}',
              style: HomeDesign.mrp.copyWith(fontSize: 10.5),
            ),
          ],
        ],
      ),
    );
  }
}
