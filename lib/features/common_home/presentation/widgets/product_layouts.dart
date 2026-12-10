
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

/// Height of a product card for a given width (image area grows with width).
double commonCardHeight(double width) => width * 0.86 + 94;

/// Horizontal slider of product cards (the default section layout).
class ProductRail extends StatelessWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductTap;

  const ProductRail({super.key, required this.products, required this.onProductTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Three whole cards on the screen (the rest scroll in).
        const gap = 8.0;
        const perRow = HomeDesign.productsPerRow;
        final width = ((constraints.maxWidth - HomeDesign.pagePadding * 2 - gap * (perRow - 1)) / perRow)
            .clamp(72.0, 220.0);
        return SizedBox(
          // Extra room so the card shadow is not clipped by the list.
          height: CompactProductCard.heightFor(width) + 12,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 2, HomeDesign.pagePadding, 10),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: gap),
            itemBuilder: (context, i) => SizedBox(
              width: width,
              child: CompactProductCard(product: products[i], onTap: () => onProductTap(products[i])),
            ),
          ),
        );
      },
    );
  }
}

/// Grid of product cards, [HomeDesign.productsPerRow] (3) in every row.
/// Used for sections with more than one row, and for listings.
/// ([columns] is kept for older callers; every grid now shows 3 per row.)
class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductTap;
  final int columns;

  const ProductGrid({super.key, required this.products, required this.onProductTap, this.columns = 2});

  /// Columns of a product grid: always [HomeDesign.productsPerRow].
  static int columnsFor(double width, {int wanted = HomeDesign.productsPerRow}) =>
      HomeDesign.productsPerRow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = columnsFor(constraints.maxWidth - HomeDesign.pagePadding * 2, wanted: columns);
        final itemWidth =
            (constraints.maxWidth - HomeDesign.pagePadding * 2 - HomeDesign.itemGap * (cols - 1)) / cols;
        // CompactProductCard is built for narrow cards (3 per row) and never overflows.
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: HomeDesign.itemGap,
            mainAxisSpacing: HomeDesign.itemGap,
            mainAxisExtent: CompactProductCard.heightFor(itemWidth),
          ),
          itemBuilder: (context, i) =>
              CompactProductCard(product: products[i], onTap: () => onProductTap(products[i])),
        );
      },
    );
  }
}

/// Grid delegate for scrolling listings, sized for [CompactProductCard]s,
/// [HomeDesign.productsPerRow] (3) per row.
SliverGridDelegate commonProductGridDelegate(double viewportWidth) {
  const cols = HomeDesign.productsPerRow;
  final itemWidth = (viewportWidth - HomeDesign.pagePadding * 2 - HomeDesign.itemGap * (cols - 1)) / cols;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    crossAxisSpacing: HomeDesign.itemGap,
    mainAxisSpacing: HomeDesign.itemGap,
    mainAxisExtent: CompactProductCard.heightFor(itemWidth),
  );
}

/// Grid of [CompactProductCard]s, [perRow] (3) in every row of a [width]-wide
/// grid (its padding already taken off).
SliverGridDelegate compactProductGridDelegate(double width, {int perRow = HomeDesign.productsPerRow, double gap = 8}) {
  final cardWidth = ((width - gap * (perRow - 1)) / perRow).clamp(60.0, 400.0);
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: perRow,
    crossAxisSpacing: gap,
    mainAxisSpacing: gap + 2,
    mainAxisExtent: CompactProductCard.heightFor(cardWidth),
  );
}
