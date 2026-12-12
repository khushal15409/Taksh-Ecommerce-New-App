import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/home_config.dart';
import 'package:taksh_e_commerce/features/common_home/domain/repositories/common_catalog_repository.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

class GetHomeConfig {
  final CommonCatalogRepository _repository;
  const GetHomeConfig(this._repository);

  ResultFuture<HomeConfig> call() => _repository.getHomeConfig();
}

class GetCommonDashboard {
  final CommonCatalogRepository _repository;
  const GetCommonDashboard(this._repository);

  ResultFuture<CommonDashboard> call(CatalogLocation location) => _repository.getDashboard(location);
}

class GetCommonCategories {
  final CommonCatalogRepository _repository;
  const GetCommonCategories(this._repository);

  ResultFuture<List<CommonCategory>> call(CatalogLocation location) =>
      _repository.getCategories(location);
}

class GetCommonProducts {
  final CommonCatalogRepository _repository;
  const GetCommonProducts(this._repository);

  ResultFuture<CommonProductPage> call(
    CatalogLocation location, {
    int? categoryId,
    int? vendorId,
    String? search,
    int page = 1,
    int limit = 20,
  }) =>
      _repository.getProducts(location,
          categoryId: categoryId, vendorId: vendorId, search: search, page: page, limit: limit);
}

class SearchCommonProducts {
  final CommonCatalogRepository _repository;
  const SearchCommonProducts(this._repository);

  ResultFuture<List<ProductModel>> call(CatalogLocation location, String keyword, {int limit = 30}) =>
      _repository.search(location, keyword, limit: limit);
}

class SearchCommonProductsByImage {
  final CommonCatalogRepository _repository;
  const SearchCommonProductsByImage(this._repository);

  ResultFuture<ImageSearchResult> call(CatalogLocation location, String imagePath, {int limit = 30}) =>
      _repository.searchByImage(location, imagePath, limit: limit);
}

class ResolveCommonProduct {
  final CommonCatalogRepository _repository;
  const ResolveCommonProduct(this._repository);

  ResultFuture<int?> call(CatalogLocation location, int productId) =>
      _repository.resolveProduct(location, productId);
}
