import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart' show CatalogLocation;
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/product/data/models/paginated_products_model.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/paginated_products.dart';

/// A shop (approved vendor) as the Shops screens show it.
class Shop {
  final int id;
  final String name;
  final String? logoUrl;
  final String? coverUrl;
  final int productsCount;
  final double rating;
  final int reviewsCount;
  final List<String> categories;
  final String? location;
  final List<ShopCategory> categoryList;
  final List<String> previewImages;

  /// Straight-line km from the customer, when the list was asked with a location.
  final double? distanceKm;

  /// The shop is inside the Quick delivery radius of the customer.
  final bool quickAvailable;

  /// The shop is open. A closed shop stays listed and its card shows [tag].
  final bool isOpen;

  /// "Closed" for a closed shop, else null (the server's wording).
  final String? tag;

  /// The "About" details (shop details screen only; null on list cards).
  final ShopAbout? about;

  const Shop({
    required this.id,
    required this.name,
    this.logoUrl,
    this.coverUrl,
    this.productsCount = 0,
    this.rating = 0,
    this.reviewsCount = 0,
    this.categories = const [],
    this.location,
    this.categoryList = const [],
    this.previewImages = const [],
    this.distanceKm,
    this.quickAvailable = false,
    this.isOpen = true,
    this.tag,
    this.about,
  });

  String get initial => name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();

  /// "Grocery • Daily Needs"
  String get tagline => categories.take(2).join(' • ');

  factory Shop.fromJson(Map<String, dynamic> json) {
    String? str(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    return Shop(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: str(json['name']) ?? 'Shop',
      logoUrl: str(json['logo_url']),
      coverUrl: str(json['cover_url']),
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
      rating: double.tryParse('${json['rating'] ?? 0}') ?? 0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      categories: ((json['categories'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      location: str(json['location']),
      previewImages: ((json['preview_images'] as List?) ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      quickAvailable: json['quick_available'] == true,
      // Older servers do not send these: the shop is then simply open.
      isOpen: json['is_open'] != false,
      tag: str(json['tag']),
      about: json['about'] is Map ? ShopAbout.fromJson(Map<String, dynamic>.from(json['about'] as Map)) : null,
      categoryList: ((json['categories_list'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ShopCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}

/// What the shop's About tab shows about the seller. The server sends only
/// business details: never a way to contact the seller (no phone, email or
/// street address), so the app has no field for them either.
class ShopAbout {
  final String? businessName;
  final String? ownerName;
  final String? city;
  final String? state;
  final String? pincode;
  final List<String> categories;
  final String? gstNumber;
  final String? fssaiNumber;
  final bool verified;
  final DateTime? memberSince;

  const ShopAbout({
    this.businessName,
    this.ownerName,
    this.city,
    this.state,
    this.pincode,
    this.categories = const [],
    this.gstNumber,
    this.fssaiNumber,
    this.verified = false,
    this.memberSince,
  });

  /// "Surat, Gujarat - 395003"
  String? get area {
    final place = [city, state].whereType<String>().join(', ');
    if (place.isEmpty) return pincode;
    return pincode == null ? place : '$place - $pincode';
  }

  factory ShopAbout.fromJson(Map<String, dynamic> json) {
    String? str(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    return ShopAbout(
      businessName: str(json['business_name']),
      ownerName: str(json['owner_name']),
      city: str(json['city']),
      state: str(json['state']),
      pincode: str(json['pincode']),
      categories: ((json['categories'] as List?) ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      gstNumber: str(json['gst_number']),
      fssaiNumber: str(json['fssai_number']),
      verified: json['verified'] == true,
      memberSince: DateTime.tryParse(json['member_since']?.toString() ?? ''),
    );
  }
}

/// A category chip / tile (name, how many shops or products).
class ShopCategory {
  final int id;
  final String name;
  final int count;
  final String? imageUrl;

  const ShopCategory({
    required this.id,
    required this.name,
    this.count = 0,
    this.imageUrl,
  });

  factory ShopCategory.fromJson(Map<String, dynamic> json) => ShopCategory(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name']?.toString() ?? '',
        count: (json['count'] as num?)?.toInt() ?? 0,
        imageUrl: json['image_url']?.toString(),
      );
}

class ShopsPage {
  final List<Shop> shops;
  final List<ShopCategory> categories; // only sent with page 1
  final int currentPage;
  final int lastPage;
  final int total;

  /// The server's own "is there another page" answer (null on older servers).
  final bool? serverHasMore;

  const ShopsPage({
    required this.shops,
    required this.categories,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.serverHasMore,
  });

  bool get hasMore => serverHasMore ?? currentPage < lastPage;
}

/// Talks to GET /ecommerce/shops, /ecommerce/shops/{id} and
/// /ecommerce/products?vendor_id={id}.
class ShopsApi {
  final ApiClient _client;

  ShopsApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  Map<String, dynamic> _data(dynamic body) {
    final map = body as Map;
    if (map['success'] != true) {
      throw Exception(map['message']?.toString() ?? 'Something went wrong');
    }
    return Map<String, dynamic>.from(map['data'] as Map);
  }

  Future<ShopsPage> getShops({
    String? search,
    int? categoryId,
    String sort = 'popular',
    int page = 1,
    int limit = 12,
    double? latitude,
    double? longitude,
    String? pincode,
  }) async {
    final response = await _client.get(
      ApiConstants.ecommerceShops,
      queryParameters: {
        'page': page,
        'limit': limit,
        'sort': sort,
        // With a location every shop gets its distance; sort=nearest orders by it.
        if (latitude != null && longitude != null) ...{'latitude': latitude, 'longitude': longitude},
        if (pincode != null && RegExp(r'^\d{6}$').hasMatch(pincode) && pincode != '000000') 'pincode': pincode,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (categoryId != null) 'category_id': categoryId,
      },
    );
    final data = _data(response.data);
    final pg = Map<String, dynamic>.from((data['pagination'] as Map?) ?? {});
    return ShopsPage(
      shops: ((data['shops'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Shop.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      categories: ((data['categories'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ShopCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      currentPage: (pg['current_page'] as num?)?.toInt() ?? page,
      lastPage: (pg['last_page'] as num?)?.toInt() ?? 1,
      total: (pg['total'] as num?)?.toInt() ?? 0,
      serverHasMore: pg['has_more'] is bool ? pg['has_more'] as bool : null,
    );
  }

  /// Banners the admin set up for the Shops screens (Banners > Shops tab).
  /// Never throws: an empty list makes the screen show its built-in banner.
  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _client.get(
        ApiConstants.ecommerceBanners,
        queryParameters: {'type': 'shop', 'device_type': 'mobile'},
      );
      final body = response.data;
      final raw = body is Map ? body['data'] : null;
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => b.imageUrl.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  /// With a [location] the shop's product count and categories are counted for
  /// what the customer can order there (as the shop's product list shows them).
  Future<Shop> getShop(int id, {CatalogLocation? location}) async {
    final response = await _client.get(
      ApiConstants.ecommerceShop(id),
      queryParameters: location?.toQuery(),
    );
    return Shop.fromJson(_data(response.data));
  }

  Future<PaginatedProducts> getShopProducts(
    int shopId, {
    int? categoryId,
    String? search,
    int page = 1,
    int limit = 12,
  }) async {
    final response = await _client.get(
      ApiConstants.ecommerceProducts,
      queryParameters: {
        'vendor_id': shopId,
        'page': page,
        'limit': limit,
        if (categoryId != null) 'category_id': categoryId,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    return PaginatedProductsModel.fromJson(_data(response.data));
  }
}
