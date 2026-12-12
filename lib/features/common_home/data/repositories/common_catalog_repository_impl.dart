import 'package:dartz/dartz.dart';
import 'package:taksh_e_commerce/core/error/exceptions.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/core/network/network_info.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/common_home/data/datasources/common_catalog_remote_datasource.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/home_config.dart';
import 'package:taksh_e_commerce/features/common_home/domain/repositories/common_catalog_repository.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

class CommonCatalogRepositoryImpl implements CommonCatalogRepository {
  final CommonCatalogRemoteDataSource _remote;
  final NetworkInfo _networkInfo;

  const CommonCatalogRepositoryImpl({
    required CommonCatalogRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remote = remoteDataSource,
        _networkInfo = networkInfo;

  /// Same mapping as the other repositories: offline → NetworkFailure, typed
  /// exceptions → their failure, anything else → GeneralFailure.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure('No internet connection'));
    }
    try {
      return Right(await call());
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } on NotFoundException catch (e) {
      // 404: this server has no common catalog API (e.g. an older admin).
      return Left(NotFoundFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(GeneralFailure(e.toString()));
    }
  }

  @override
  ResultFuture<HomeConfig> getHomeConfig() => _guard(_remote.getHomeConfig);

  @override
  ResultFuture<CommonDashboard> getDashboard(CatalogLocation location) =>
      _guard(() => _remote.getDashboard(location));

  @override
  ResultFuture<List<CommonCategory>> getCategories(CatalogLocation location) =>
      _guard(() => _remote.getCategories(location));

  @override
  ResultFuture<CommonProductPage> getProducts(
    CatalogLocation location, {
    int? categoryId,
    int? vendorId,
    String? search,
    int page = 1,
    int limit = 20,
  }) =>
      _guard(() => _remote.getProducts(location,
          categoryId: categoryId, vendorId: vendorId, search: search, page: page, limit: limit));

  @override
  ResultFuture<List<ProductModel>> search(CatalogLocation location, String keyword, {int limit = 30}) =>
      _guard(() => _remote.search(location, keyword, limit: limit));

  @override
  ResultFuture<ImageSearchResult> searchByImage(CatalogLocation location, String imagePath, {int limit = 30}) =>
      _guard(() => _remote.searchByImage(location, imagePath, limit: limit));

  @override
  ResultFuture<int?> resolveProduct(CatalogLocation location, int productId) =>
      _guard(() => _remote.resolveProduct(location, productId));
}
