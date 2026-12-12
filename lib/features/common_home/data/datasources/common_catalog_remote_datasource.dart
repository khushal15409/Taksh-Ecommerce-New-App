import 'package:dio/dio.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/error/exceptions.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/core/utils/logger/logger.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/home_config.dart';
import 'package:taksh_e_commerce/features/home/data/models/dashboard_section_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

/// Calls the /common/* and /app/home-config endpoints. Every response uses the
/// usual `{success, message, data}` envelope.
abstract class CommonCatalogRemoteDataSource {
  Future<HomeConfig> getHomeConfig();
  Future<CommonDashboard> getDashboard(CatalogLocation location);
  Future<List<CommonCategory>> getCategories(CatalogLocation location);
  Future<CommonProductPage> getProducts(
    CatalogLocation location, {
    int? categoryId,
    int? vendorId,
    String? search,
    int page,
    int limit,
  });
  Future<List<ProductModel>> search(CatalogLocation location, String keyword, {int limit});
  Future<ImageSearchResult> searchByImage(CatalogLocation location, String imagePath, {int limit});
  Future<int?> resolveProduct(CatalogLocation location, int productId);
}

class CommonCatalogRemoteDataSourceImpl implements CommonCatalogRemoteDataSource {
  final ApiClient _apiClient;
  static final _log = loggerWithContext({'feature': 'common_home', 'layer': 'datasource'});

  const CommonCatalogRemoteDataSourceImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  /// `data` of a successful envelope, or a ServerException.
  Future<DataMap> _get(String path, Map<String, dynamic> query) async {
    try {
      final response = await _apiClient.get(path, queryParameters: query);
      final body = response.data;
      if (body is! Map) throw const ServerException('Unexpected response');
      if (body['success'] != true) {
        throw ServerException(body['message']?.toString() ?? 'Something went wrong');
      }
      final data = body['data'];
      return data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    } catch (e, st) {
      _log.errorWithContext('Request failed', {'endpoint': path, 'error_type': e.runtimeType.toString()}, e, st);
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  static List<ProductModel> _products(dynamic raw) => (raw is List ? raw : const [])
      .whereType<Map>()
      .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  @override
  Future<HomeConfig> getHomeConfig() async =>
      HomeConfig.fromJson(await _get(ApiConstants.homeConfig, const {}));

  @override
  Future<CommonDashboard> getDashboard(CatalogLocation location) async {
    final data = await _get(ApiConstants.commonDashboard, {
      ...location.toQuery(),
      'device_type': 'mobile',
    });
    final sections = (data['sections'] is List ? data['sections'] as List : const [])
        .whereType<Map>()
        .map((e) => DashboardSectionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
    return CommonDashboard(
      locationValid: data['location_valid'] == true,
      quickServiceable: data['quick_serviceable'] == true,
      quickRadiusKm: (data['quick_radius_km'] as num?)?.toInt() ?? 10,
      sections: sections,
    );
  }

  @override
  Future<List<CommonCategory>> getCategories(CatalogLocation location) async {
    final data = await _get(ApiConstants.commonCategories, location.toQuery());
    return (data['categories'] is List ? data['categories'] as List : const [])
        .whereType<Map>()
        .map((e) => CommonCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  @override
  Future<CommonProductPage> getProducts(
    CatalogLocation location, {
    int? categoryId,
    int? vendorId,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final data = await _get(ApiConstants.commonProducts, {
      ...location.toQuery(),
      if (categoryId != null) 'category_id': categoryId,
      if (vendorId != null) 'vendor_id': vendorId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      'page': page,
      'limit': limit,
    });
    return CommonProductPage(
      products: _products(data['data']),
      currentPage: (data['current_page'] as num?)?.toInt() ?? page,
      lastPage: (data['last_page'] as num?)?.toInt() ?? page,
      total: (data['total'] as num?)?.toInt() ?? 0,
      quickServiceable: data['quick_serviceable'] == true,
    );
  }

  @override
  Future<List<ProductModel>> search(CatalogLocation location, String keyword, {int limit = 30}) async {
    final data = await _get(ApiConstants.commonSearch, {
      ...location.toQuery(),
      'keyword': keyword,
      'limit': limit,
    });
    return _products(data['data']);
  }

  /// Uploads the photo (already resized by the picker). The server reads it with
  /// an AI service, so this one request may take longer than the usual 30 s.
  @override
  Future<ImageSearchResult> searchByImage(CatalogLocation location, String imagePath, {int limit = 30}) async {
    const path = ApiConstants.commonImageSearch;
    try {
      final form = FormData.fromMap({
        ...location.toQuery().map((k, v) => MapEntry(k, v.toString())),
        'limit': limit.toString(),
        'image': await MultipartFile.fromFile(imagePath, filename: 'search.jpg'),
      });
      final response = await _apiClient.post(
        path,
        data: form,
        options: Options(receiveTimeout: const Duration(seconds: 45), sendTimeout: const Duration(seconds: 45)),
      );
      final body = response.data;
      if (body is! Map) throw const ServerException('Unexpected response');
      if (body['success'] != true) {
        throw ServerException(body['message']?.toString() ?? 'Something went wrong');
      }
      final data = body['data'] is Map ? Map<String, dynamic>.from(body['data'] as Map) : <String, dynamic>{};
      final detected = data['detected']?.toString().trim();
      return ImageSearchResult(
        keyword: data['keyword']?.toString().trim() ?? '',
        detected: (detected == null || detected.isEmpty) ? null : detected,
        products: _products(data['data']),
      );
    } catch (e, st) {
      _log.errorWithContext('Request failed', {'endpoint': path, 'error_type': e.runtimeType.toString()}, e, st);
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<int?> resolveProduct(CatalogLocation location, int productId) async {
    final data = await _get(ApiConstants.commonResolveProduct(productId), location.toQuery());
    return (data['product_id'] as num?)?.toInt();
  }
}
