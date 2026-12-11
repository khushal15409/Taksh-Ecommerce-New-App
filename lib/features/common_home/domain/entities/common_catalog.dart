import 'package:equatable/equatable.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

/// A category of the common category list, with how many products it shows here.
class CommonCategory extends Equatable {
  final int id;
  final String name;
  final String? imageUrl;
  final String? iconUrl;
  final int productsCount;
  final List<CommonCategory> children;

  const CommonCategory({
    required this.id,
    required this.name,
    this.imageUrl,
    this.iconUrl,
    this.productsCount = 0,
    this.children = const [],
  });

  String? get picture => (iconUrl?.isNotEmpty ?? false) ? iconUrl : imageUrl;

  factory CommonCategory.fromJson(Map<String, dynamic> json) {
    String? str(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty || s == 'null') ? null : s;
    }

    return CommonCategory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: str(json['name']) ?? '',
      imageUrl: str(json['image_url']),
      iconUrl: str(json['icon_url']),
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
      children: ((json['children'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => CommonCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }

  @override
  List<Object?> get props => [id, name, imageUrl, iconUrl, productsCount, children];
}

/// One page of the common product listing.
class CommonProductPage extends Equatable {
  final List<ProductModel> products;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool quickServiceable;

  const CommonProductPage({
    required this.products,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.quickServiceable = false,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [products, currentPage, lastPage, total, quickServiceable];
}

/// Where the customer is, as sent to the common endpoints. All optional: with
/// no location the server shows Standard products only.
class CatalogLocation extends Equatable {
  final double? latitude;
  final double? longitude;
  final String? pincode;

  const CatalogLocation({this.latitude, this.longitude, this.pincode});

  static const none = CatalogLocation();

  bool get hasCoordinates => latitude != null && longitude != null;

  Map<String, dynamic> toQuery() => {
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (pincode != null && pincode!.trim().isNotEmpty && pincode != '000000')
          'pincode': pincode!.trim(),
      };

  /// Same place for listing purposes (about 10 m).
  String get key =>
      '${latitude?.toStringAsFixed(4) ?? '-'}|${longitude?.toStringAsFixed(4) ?? '-'}|${pincode ?? '-'}';

  @override
  List<Object?> get props => [latitude, longitude, pincode];
}

/// Result of an image search: the products found, the search words the server
/// read from the photo ([keyword], empty when it saw no product) and what the
/// photo shows ([detected]).
class ImageSearchResult extends Equatable {
  final String keyword;
  final String? detected;
  final List<ProductModel> products;

  const ImageSearchResult({required this.keyword, this.detected, this.products = const []});

  @override
  List<Object?> get props => [keyword, detected, products];
}
