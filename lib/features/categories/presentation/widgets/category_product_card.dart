import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/delivery_tag.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/cart/presentation/widgets/product_add_to_cart_button.dart';
import 'package:taksh_e_commerce/features/home/domain/entities/product_variant_info.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/wishlist_heart_button.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product.dart';

/// Product card used in the categories / express product grids.
///
/// Visually mirrors the dashboard `ProductCard` (white card, contained image
/// with discount badge, wishlist heart and round add button overlay, name,
/// rating and price) so listings look identical across the app.
class CategoryProductCard extends StatefulWidget {
  final Product product;
  final bool showDeliveryTime;

  const CategoryProductCard({
    super.key,
    required this.product,
    this.showDeliveryTime = true,
  });

  /// Grid cell height for a card [cellWidth] wide.
  ///
  /// Fixed part: padding 16, gap 8, 2-line name ~33, rating ~19, gap 4,
  /// price ~18 (= ~98), plus the delivery chip ~25 when shown. The picture
  /// box (Expanded) gets 0.9 x the inner width, so 3 cards per row on a
  /// phone (~80-110 wide) still have a readable picture and never overflow.
  static double gridExtent(double cellWidth, {required bool showDeliveryTime}) =>
      (cellWidth - 16).clamp(40.0, 600.0) * 0.9 + (showDeliveryTime ? 128.0 : 104.0);

  @override
  State<CategoryProductCard> createState() => _CategoryProductCardState();
}

class _CategoryProductCardState extends State<CategoryProductCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  Product get product => widget.product;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  /// Get the first variant ID for cart functionality
  int? get _firstVariantId {
    if (product.variants == null || product.variants!.isEmpty) return null;
    return product.variants!.first.id;
  }

  int? get _discountPercentage {
    if (!product.hasDiscount) return null;
    final discount =
        ((product.originalPrice! - product.salePrice!) /
                product.originalPrice! *
                100)
            .round();
    return discount > 0 ? discount : null;
  }

  void _openDetails() {
    context.push(
      AppRoutes.productDetails(product.id),
      extra: ProductDetailsExtra(
        inStock: product.inStock,
        outOfStockMessage: product.outOfStockMessage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.primaryImageUrl;
    final displayPrice = product.salePrice ?? product.originalPrice;
    final discount = _discountPercentage;
    final hasRating = (product.ratingSummary?.averageRating ?? 0) > 0;

    return GestureDetector(
      onTap: _openDetails,
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) => _scaleController.reverse(),
      onTapCancel: () => _scaleController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) =>
            Transform.scale(scale: _scaleAnimation.value, child: child),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: HomeDesign.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVisualCard(imageUrl, discount),
              const SizedBox(height: 8),
              if (widget.showDeliveryTime) ...[
                _buildDeliveryChip(),
                const SizedBox(height: 5),
              ],
              _buildName(),
              if (hasRating) ...[
                const SizedBox(height: 4),
                _buildRatingRow(),
              ],
              const SizedBox(height: 4),
              _buildPriceRow(displayPrice, discount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisualCard(String? imageUrl, int? discount) {
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return Expanded(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F9F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 20, 10, 14),
                      child: hasImage
                          ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.contain,
                              placeholder: (_, __) => Center(
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: HomeDesign.brandGreen,
                                  ),
                                ),
                              ),
                              errorWidget: (_, __, ___) => const Icon(
                                Icons.image_rounded,
                                size: 30,
                                color: AppColors.grey400,
                              ),
                            )
                          : const Icon(
                              Icons.image_rounded,
                              size: 30,
                              color: AppColors.grey400,
                            ),
                    ),
                    if (!product.canOrder)
                      Container(
                        color: Colors.white.withOpacity(0.7),
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: HomeDesign.ink.withOpacity(0.78),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: HomeDesign.softShadow,
                          ),
                          child: Text(
                            product.availability?.status.isLocationLevel ==
                                    true
                                ? AppLocalizations.of(context)!
                                      .quickBadgeNotInArea
                                : 'Out of\nStock',
                            textAlign: TextAlign.center,
                            style: HomeDesign.badge.copyWith(
                              fontSize: 11.5,
                              height: 1.2,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (discount != null)
            Positioned(top: 6, left: 6, child: _buildDiscountBadge(discount)),
          Positioned(
            top: 2,
            right: 2,
            child: WishlistHeartButton(productId: product.id, size: 16),
          ),
          Positioned(right: 5, bottom: 5, child: _buildAddButton(imageUrl)),
        ],
      ),
    );
  }

  Widget _buildAddButton(String? imageUrl) {
    return ProductAddToCartButton(
      productId: product.id,
      productVariantId: _firstVariantId,
      style: ProductAddToCartButtonStyle.outlinedGreen,
      inStock: product.canOrder,
      isQuickDelivery: widget.showDeliveryTime,
      variants: ProductVariantInfo.fromProductVariants(product.variants),
      productName: product.name,
      productImageUrl: imageUrl,
      compactCircle: true,
    );
  }

  Widget _buildDiscountBadge(int discount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: HomeDesign.discountRed,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Text(
        '$discount% OFF',
        style: HomeDesign.badge.copyWith(letterSpacing: 0.2),
      ),
    );
  }

  /// Quick delivery time badge (bolt icon + "30 min"), same as every card.
  Widget _buildDeliveryChip() {
    return const DeliveryBadge(quick: true, compact: true);
  }

  Widget _buildName() {
    return Text(
      product.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: HomeDesign.productName.copyWith(fontSize: 12.5),
    );
  }

  Widget _buildRatingRow() {
    final summary = product.ratingSummary!;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 14, color: HomeDesign.starYellow),
          const SizedBox(width: 2),
          Text(
            summary.averageRating.toStringAsFixed(1),
            style: HomeDesign.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: HomeDesign.inkSoft,
              height: 1.2,
            ),
          ),
          if (summary.totalReviews > 0)
            Text(
              ' (${summary.totalReviews})',
              style: HomeDesign.caption.copyWith(fontSize: 11, height: 1.2),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(double? displayPrice, int? discount) {
    if (displayPrice == null) {
      return Text(
        'View details',
        style: HomeDesign.productName.copyWith(color: HomeDesign.brandGreen),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '₹${_formatPrice(displayPrice)}',
            style: HomeDesign.price.copyWith(fontSize: 15, height: 1.2),
          ),
          if (discount != null && product.originalPrice != null) ...[
            const SizedBox(width: 6),
            Text(
              '₹${_formatPrice(product.originalPrice!)}',
              style: HomeDesign.mrp.copyWith(fontSize: 11, height: 1.2),
            ),
          ],
        ],
      ),
    );
  }

  String _formatPrice(num value) {
    final roundedValue = value.truncateToDouble();
    if (value.toDouble() == roundedValue) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(2);
  }
}
