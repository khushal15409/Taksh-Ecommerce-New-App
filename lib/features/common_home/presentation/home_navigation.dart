import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/pages/view_all_products_page.dart';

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

/// "View All" of a product section: each card keeps its own cart bucket.
void openCommonViewAll(BuildContext context, String title, List<ProductModel> products) {
  context.push(
    AppRoutes.viewAllProducts,
    extra: ViewAllProductsArgs(title: title, products: products),
  );
}

/// Where a banner leads. The server already swapped a product banner's id for
/// the version available at the customer's location.
void openCommonBanner(BuildContext context, BannerModel banner) {
  final id = banner.redirectId;
  switch (banner.redirectType) {
    case 'product':
      if (id != null) context.push(AppRoutes.productDetails(id));
    case 'category':
      if (id != null) context.push(AppRoutes.categoriesToCategory(id));
    default:
      // "external" banners carry no link in the banner API, and "none" opens nothing.
      break;
  }
}
