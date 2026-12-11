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

/// Soft shadow of the product cards.
const List<BoxShadow> _cardShadow = [
  BoxShadow(color: Color(0x12000000), blurRadius: 14, offset: Offset(0, 5)),
];

/// Pale wash behind the product picture.
const Color _imageWash = Color(0xFFF6F8F6);

/// Greyscale filter for the picture of a product that cannot be ordered.
const ColorFilter _greyscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

/// Picture of [image] (or the fallback icon), greyed out when [greyed].
Widget _productImage(String? image, {required bool greyed}) {
  final Widget picture = (image != null && image.isNotEmpty)
      ? CachedNetworkImage(
          imageUrl: image,
          fit: BoxFit.contain,
          placeholder: (_, __) => const SizedBox.shrink(),
          errorWidget: (_, __, ___) => const _ImageFallback(),
        )
      : const _ImageFallback();
  if (!greyed) return picture;
  return Opacity(opacity: 0.55, child: ColorFiltered(colorFilter: _greyscale, child: picture));
}

/// "x% OFF" ribbon on the top-left corner of the picture box.
class _DiscountRibbon extends StatelessWidget {
  final String label;
  final double fontSize;
  final double cornerRadius;
  final EdgeInsets padding;

  const _DiscountRibbon({
    required this.label,
    required this.fontSize,
    required this.cornerRadius,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [HomeDesign.orange, HomeDesign.orangeDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(cornerRadius),
          bottomRight: Radius.circular(cornerRadius),
        ),
      ),
      child: Text(label, style: HomeDesign.badge.copyWith(fontSize: fontSize, letterSpacing: 0.2)),
    );
  }
}

/// Small pill shown over the picture of a product that cannot be ordered.
class _OutOfStockPill extends StatelessWidget {
  final String label;
  final double fontSize;

  const _OutOfStockPill({required this.label, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.8, vertical: fontSize * 0.35),
      decoration: BoxDecoration(
        color: HomeDesign.ink.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Text(label, style: HomeDesign.badge.copyWith(fontSize: fontSize)),
    );
  }
}

/// Heart in a small white disc, so it reads on the tinted picture box.
class _HeartDisc extends StatelessWidget {
  final Widget child;

  const _HeartDisc({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      child: child,
    );
  }
}

/// Product card of the common home design: discount pill, wishlist heart,
/// image, name, price + MRP, the orange add button and, at the bottom, the
/// delivery tag the server sent (Quick, or the Standard 1 / 2 day estimate).
/// The cart files the product by its own version.
class CommonProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const CommonProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    final discount = discountPercentOf(product);
    final l10n = AppLocalizations.of(context)!;
    final image = product.imageUrl?.trim();
    const imageRadius = BorderRadius.all(Radius.circular(12));

    // Height budget (parent gives commonCardHeight(w) = 0.86w + 94):
    // padding 8 + 8, gap 6, name 32, gap 4, price/add row <= 34 => 92 fixed,
    // plus gap 4 + tag 18 when there is a delivery tag; the picture box
    // (Expanded) takes the rest, so the card never overflows.
    return Material(
      color: Colors.white,
      borderRadius: HomeDesign.cardRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: HomeDesign.cardRadius,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: HomeDesign.cardRadius,
            border: Border.all(color: HomeDesign.line),
            boxShadow: _cardShadow,
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(color: _imageWash, borderRadius: imageRadius),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 22, 10, 8),
                          child: _productImage(image, greyed: !product.canOrder),
                        ),
                      ),
                    ),
                    if (!product.canOrder)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            borderRadius: imageRadius,
                          ),
                          child: Center(
                            child: _OutOfStockPill(label: l10n.outOfStock, fontSize: 10.5),
                          ),
                        ),
                      ),
                    if (discount != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: _DiscountRibbon(
                          label: l10n.homeDiscountOff(discount),
                          fontSize: 10,
                          cornerRadius: 12,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: _HeartDisc(
                        child: WishlistHeartButton(productId: product.id, size: 16),
                      ),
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
              const SizedBox(height: 4),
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
                          Text('₹${formatRupees(product.salePrice)}', style: HomeDesign.price.copyWith(fontSize: 16)),
                          if (discount != null) ...[
                            const SizedBox(width: 5),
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
              if (DeliveryTag.hasLabel(product)) ...[
                const SizedBox(height: 4),
                SizedBox(
                  height: 18,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DeliveryTag(product: product, compact: true),
                  ),
                ),
              ],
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

  /// Height of the bottom row: delivery tag on the left, "+" on the right.
  static const double actionRowHeight = 26;

  /// Height of a card [width] wide.
  ///
  /// Fixed part 59 (padding 4 + 4, gap 5, name 26, gap 2, price 18), the
  /// bottom row (gap 3 + [actionRowHeight]) plus a picture box of
  /// 0.92 * width + 3: never overflows at any width.
  static double heightFor(double width) => width * 0.92 + 62 + 3 + actionRowHeight;

  @override
  Widget build(BuildContext context) {
    final discount = discountPercentOf(product);
    final l10n = AppLocalizations.of(context)!;
    final image = product.imageUrl?.trim();
    const radius = BorderRadius.all(Radius.circular(14));
    const imageRadius = BorderRadius.all(Radius.circular(10));

    return Material(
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
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(color: _imageWash, borderRadius: imageRadius),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(5, 15, 5, 5),
                          child: _productImage(image, greyed: !product.canOrder),
                        ),
                      ),
                    ),
                    if (!product.canOrder)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            borderRadius: imageRadius,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _OutOfStockPill(label: l10n.outOfStock, fontSize: 8.5),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (discount != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: _DiscountRibbon(
                          label: l10n.homeDiscountOff(discount),
                          fontSize: 8,
                          cornerRadius: 10,
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                        ),
                      ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Transform.scale(
                        scale: 0.8,
                        child: _HeartDisc(
                          child: WishlistHeartButton(productId: product.id, size: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: SizedBox(
                  height: 26,
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HomeDesign.productName.copyWith(fontSize: 10, height: 1.25),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: SizedBox(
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
              ),
              // Bottom row: the delivery time (Quick "15 min" / Standard "2 days",
              // worked out by the server from the shop's distance) on the left
              // and the "+" (or the quantity pill once added) on the right.
              const SizedBox(height: 3),
              SizedBox(
                height: actionRowHeight,
                child: LayoutBuilder(
                  builder: (context, row) {
                    final hasTag = DeliveryTag.hasLabel(product);
                    // With a tag the button keeps at most ~60% of the row, so
                    // the tag stays readable (it ends in "..." if still too long).
                    final buttonMax = hasTag ? row.maxWidth * 0.6 : row.maxWidth;
                    return Row(
                      children: [
                        Expanded(
                          child: hasTag
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 2),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: DeliveryTag(product: product, compact: true),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(width: 3),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: buttonMax, maxHeight: actionRowHeight),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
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
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
