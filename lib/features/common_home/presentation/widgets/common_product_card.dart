import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/cart/presentation/widgets/product_add_to_cart_button.dart';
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
/// image, name, price + MRP and the orange add button. No Quick / Standard tag:
/// the app has one dashboard (the cart still files the product by its version).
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

/// Small card of the home's product rows, four to a screen as in the design:
/// discount pill, heart, picture with the orange "+" on its corner, name, price
/// and MRP. The "+" (and the quantity pill it turns into) sits on the picture
/// because the card is too narrow to hold it beside the price.
class CompactProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  /// The list came from the Quick dashboard: a product whose payload does not
  /// say goes in the Quick cart (its own flag always wins).
  final bool quickFallback;

  const CompactProductCard({super.key, required this.product, this.onTap, this.quickFallback = false});

  /// Height of a card [width] wide.
  static double heightFor(double width) => width * 0.92 + 62;

  @override
  Widget build(BuildContext context) {
    final discount = discountPercentOf(product);
    final l10n = AppLocalizations.of(context)!;
    final image = product.imageUrl?.trim();
    const radius = BorderRadius.all(Radius.circular(12));

    return Material(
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
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(2, 14, 2, 4),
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
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(l10n.outOfStock, style: HomeDesign.badge.copyWith(fontSize: 9)),
                            ),
                          ),
                        ),
                      ),
                    if (discount != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: HomeDesign.discountRed,
                            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                          ),
                          child: Text(l10n.homeDiscountOff(discount), style: HomeDesign.badge.copyWith(fontSize: 8)),
                        ),
                      ),
                    Positioned(
                      top: -8,
                      right: -10,
                      child: Transform.scale(
                        scale: 0.8,
                        child: WishlistHeartButton(productId: product.id, size: 16),
                      ),
                    ),
                    // "+" (or the quantity pill once added), scaled down to fit the card.
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 28,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.bottomRight,
                          child: ProductAddToCartButton(
                            productId: product.id,
                            productVariantId: product.productVariantId,
                            style: ProductAddToCartButtonStyle.outlinedGreen,
                            inStock: product.canOrder,
                            isQuickDelivery: quickFallback ? (product.isExpress30 ?? true) : isQuickBucket(product),
                            variants: product.variants,
                            productName: product.name,
                            productImageUrl: image,
                            compactCircle: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 26,
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: HomeDesign.productName.copyWith(fontSize: 10, height: 1.25),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 18,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('₹${formatRupees(product.salePrice)}', style: HomeDesign.price.copyWith(fontSize: 13)),
                      if (discount != null) ...[
                        const SizedBox(width: 3),
                        Text('₹${formatRupees(product.originalPrice)}', style: HomeDesign.mrp.copyWith(fontSize: 9.5)),
                      ],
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
