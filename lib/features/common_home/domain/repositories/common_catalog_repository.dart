import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/home_config.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

/// The common Quick + Standard screens (home, categories, listing, search).
abstract class CommonCatalogRepository {
  ResultFuture<HomeConfig> getHomeConfig();

  ResultFuture<CommonDashboard> getDashboard(CatalogLocation location);

  ResultFuture<List<CommonCategory>> getCategories(CatalogLocation location);

  ResultFuture<CommonProductPage> getProducts(
    CatalogLocation location, {
    int? categoryId,
    int? vendorId,
    String? search,
    int page = 1,
    int limit = 20,
  });

  ResultFuture<List<ProductModel>> search(
    CatalogLocation location,
    String keyword, {
    int limit = 30,
  });

  /// Products that look like the photo at [imagePath].
  ResultFuture<ImageSearchResult> searchByImage(
    CatalogLocation location,
    String imagePath, {
    int limit = 30,
  });

  /// Id of the version of [productId] to open at this location; null = none.
  ResultFuture<int?> resolveProduct(CatalogLocation location, int productId);
}
