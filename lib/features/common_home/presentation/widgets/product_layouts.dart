import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

/// Height of a product card for a given width (image area grows with width).
double commonCardHeight(double width) => width * 0.86 + 112;

/// Horizontal slider of product cards (the default section layout).
class ProductRail extends StatelessWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductTap;

  const ProductRail({super.key, required this.products, required this.onProductTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Close to three cards on a phone (as in the home design), more on wide screens.
        final width = math.min(172.0, math.max(136.0, (constraints.maxWidth - HomeDesign.pagePadding) / 2.7));
        return SizedBox(
          height: commonCardHeight(width),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
            itemBuilder: (context, i) => SizedBox(
              width: width,
              child: CommonProductCard(product: products[i], onTap: () => onProductTap(products[i])),
            ),
          ),
        );
      },
    );
  }
}

/// Grid of product cards: [columns] per row (2 on narrow phones at most 3).
/// Used for sections with more than one row, and for listings.
class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductTap;
  final int columns;

  const ProductGrid({super.key, required this.products, required this.onProductTap, this.columns = 2});

  /// Columns that fit [width] (cards stay at least 150 wide).
  static int columnsFor(double width, {int wanted = 2}) =>
      math.max(2, math.min(wanted, (width / 150).floor()));

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = columnsFor(constraints.maxWidth - HomeDesign.pagePadding * 2, wanted: columns);
        final itemWidth =
            (constraints.maxWidth - HomeDesign.pagePadding * 2 - HomeDesign.itemGap * (cols - 1)) / cols;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: HomeDesign.itemGap,
            mainAxisSpacing: HomeDesign.itemGap,
            childAspectRatio: itemWidth / commonCardHeight(itemWidth),
          ),
          itemBuilder: (context, i) =>
              CommonProductCard(product: products[i], onTap: () => onProductTap(products[i])),
        );
      },
    );
  }
}

/// Grid delegate for scrolling listings (categories, search, shop products).
SliverGridDelegate commonProductGridDelegate(double viewportWidth) {
  final cols = ProductGrid.columnsFor(viewportWidth - HomeDesign.pagePadding * 2, wanted: 3);
  final itemWidth = (viewportWidth - HomeDesign.pagePadding * 2 - HomeDesign.itemGap * (cols - 1)) / cols;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    crossAxisSpacing: HomeDesign.itemGap,
    mainAxisSpacing: HomeDesign.itemGap,
    childAspectRatio: itemWidth / commonCardHeight(itemWidth),
  );
}
