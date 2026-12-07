import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/cart/presentation/widgets/product_add_to_cart_button.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/delivery_tag.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/wishlist_heart_button.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Cart bucket of a card on the common screens: always the product's own
/// version as the server sent it, never the screen it is shown on.
bool isQuickBucket(ProductModel product) => product.isQuick;

/// Percentage off MRP the customer gets, or null when there is none.
int? discountPercentOf(ProductModel product) {
  if (product.originalPrice <= 0 || product.salePrice >= product.originalPrice) return null;
  final value = ((product.originalPrice - product.salePrice) / product.originalPrice * 100).round();
  return value > 0 ? value : null;
}

String formatRupees(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// Product card of the common home design: discount pill, wishlist heart,
/// image, delivery tag, name, price + MRP and the orange add button.
class CommonProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const CommonProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    final discount = discountPercentOf(product);
    final l10n = AppLocalizations.of(context)!;
    final image = product.imageUrl?.trim();

    return Material(
      color: Colors.white,
      borderRadius: HomeDesign.cardRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: HomeDesign.cardRadius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: HomeDesign.cardRadius,
            border: Border.all(color: HomeDesign.line),
            boxShadow: HomeDesign.softShadow,
          ),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 18, 4, 2),
                        child: (image != null && image.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: image,
                                fit: BoxFit.contain,
                                placeholder: (_, __) => const SizedBox.shrink(),
                                errorWidget: (_, __, ___) => const _ImageFallback(),
                              )
                            : const _ImageFallback(),
                      ),
                    ),
                    if (!product.canOrder)
                      Positioned.fill(
                        child: Container(
                          color: Colors.white.withValues(alpha: 0.7),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(l10n.outOfStock, style: HomeDesign.badge.copyWith(fontSize: 11)),
                          ),
                        ),
                      ),
                    if (discount != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: HomeDesign.discountRed,
                            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                          ),
                          child: Text(l10n.homeDiscountOff(discount), style: HomeDesign.badge),
                        ),
                      ),
                    Positioned(
                      top: -4,
                      right: -6,
                      child: WishlistHeartButton(productId: product.id, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              DeliveryTag(product: product, compact: true),
              const SizedBox(height: 5),
              SizedBox(
                height: 32,
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HomeDesign.productName,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text('₹${formatRupees(product.salePrice)}', style: HomeDesign.price),
                          if (discount != null) ...[
                            const SizedBox(width: 4),
                            Text('₹${formatRupees(product.originalPrice)}', style: HomeDesign.mrp),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  ProductAddToCartButton(
                    productId: product.id,
                    productVariantId: product.productVariantId,
                    style: ProductAddToCartButtonStyle.outlinedGreen,
                    inStock: product.canOrder,
                    isQuickDelivery: isQuickBucket(product),
                    variants: product.variants,
                    productName: product.name,
                    productImageUrl: image,
                    compactCircle: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) =>
      const Center(child: Icon(Icons.image_outlined, size: 32, color: HomeDesign.line));
}
