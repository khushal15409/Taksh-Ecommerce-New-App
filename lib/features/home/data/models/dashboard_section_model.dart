import 'package:json_annotation/json_annotation.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/home/data/models/banner_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';
import 'package:taksh_e_commerce/features/home/domain/entities/dashboard_section_entity.dart';
import 'package:taksh_e_commerce/features/home_service/data/models/home_service_model.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/home_service.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/category.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';

part 'dashboard_section_model.g.dart';

/// Model for Dashboard Section data from API
@JsonSerializable(fieldRename: FieldRename.snake)
class DashboardSectionModel extends DashboardSectionEntity {
  /// Services an admin picked for a `services` section (sent in `services`,
  /// with an empty `data`, so older apps just hide the section).
  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<HomeService> sectionServices;

  /// Shops an admin picked for a `shops` section (sent in `shops`).
  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<Shop> sectionShops;

  const DashboardSectionModel({
    required super.key,
    required super.data,
    super.message,
    super.id,
    super.design,
    super.rows,
    super.itemsPerRow,
    super.contentType,
    this.sectionServices = const [],
    this.sectionShops = const [],
  });

  factory DashboardSectionModel.fromJson(DataMap json) {
    final key = json['key']?.toString() ?? '';
    final rawData = json['data'];
    final message = json['message'] as String?;
    final contentType = json['content_type']?.toString();

    // Parse data based on content_type when sent (common dashboard), else on
    // the section key (older dashboards).
    List<dynamic> parsedData;
    if (key == 'Banners' || contentType == 'banners') {
      final dataList = rawData is List ? rawData : <dynamic>[];
      parsedData = dataList
          .map((item) => BannerModel.fromJson(item as DataMap))
          .toList();
    } else if (key == 'Logo') {
      // Logo data is a map, preserve it as a single-item list
      parsedData = rawData is Map ? [rawData] : [];
    } else if (key == 'Categories' || contentType == 'categories') {
      // Parse categories from Express 30 API
      final dataList = rawData is List ? rawData : <dynamic>[];
      parsedData = dataList
          .map((item) => Category.fromJson(item as DataMap))
          .toList();
    } else {
      // All other sections contain products (Flash Deal, Trading Products, etc.)
      final dataList = rawData is List ? rawData : <dynamic>[];
      parsedData = dataList
          .map((item) => ProductModel.fromJson(item as DataMap))
          .toList();
    }

    int? asInt(dynamic v) => v is num ? v.toInt() : int.tryParse('$v');
    final design = json['design'];

    // Picked services / shops: a bad item is skipped, never the whole home.
    List<T> listOf<T>(String field, T Function(Map<String, dynamic>) parse) {
      final raw = json[field];
      if (raw is! List) return <T>[];
      final out = <T>[];
      for (final item in raw) {
        if (item is! Map) continue;
        try {
          out.add(parse(Map<String, dynamic>.from(item)));
        } catch (_) {}
      }
      return out;
    }

    return DashboardSectionModel(
      key: key,
      data: parsedData,
      message: message,
      id: asInt(json['id']),
      design: design is String && design.isNotEmpty ? design : null,
      rows: asInt(json['rows']),
      itemsPerRow: asInt(json['items_per_row']),
      contentType: contentType,
      sectionServices: contentType == 'services'
          ? listOf<HomeService>('services', HomeServiceModel.fromJson)
          : const [],
      sectionShops: contentType == 'shops' ? listOf<Shop>('shops', Shop.fromJson) : const [],
    );
  }

  @override
  List<Object?> get props => [...super.props, sectionServices, sectionShops];

  DataMap toJson() => _$DashboardSectionModelToJson(this);

  /// Get typed data as banners (if this is a banners section)
  List<BannerModel> get banners {
    if (key != 'Banners' && contentType != 'banners') return [];
    return data.whereType<BannerModel>().toList();
  }

  /// Get typed data as products (if this is a product section)
  List<ProductModel> get products {
    if (key == 'Banners' || key == 'Categories') return [];
    if (contentType != null && contentType != 'products') return [];
    return data.whereType<ProductModel>().toList();
  }

  /// Get typed data as categories (if this is a categories section)
  List<Category> get categories {
    if (key != 'Categories' && contentType != 'categories') return [];
    return data.whereType<Category>().toList();
  }
}
