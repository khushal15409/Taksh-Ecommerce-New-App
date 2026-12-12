import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

/// Opens a product card's own version (its id is the Quick or Standard one).
void openCommonProduct(BuildContext context, ProductModel product) {
  context.push(
    AppRoutes.productDetails(product.id),
    extra: {
      'inStock': product.canOrder,
      'outOfStockMessage': product.outOfStockMessage,
    },
  );
}

/// "View All" of a product section: opens the full product listing (every
/// product, nearest seller first, each in the version the customer can get here),
/// not just the few the section showed. The listing loads page by page as the
/// customer scrolls. [title] and [products] are kept so every caller still works.
void openCommonViewAll(BuildContext context, String title, List<ProductModel> products) {
  context.push(AppRoutes.allProducts);
}

/// Every banner opens the full product listing (all products, nearest seller
/// first, each in the version the customer can get here).
void openCommonBanner(BuildContext context, BannerModel banner) {
  context.push(AppRoutes.allProducts);
}
