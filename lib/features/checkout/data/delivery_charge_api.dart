import 'package:dio/dio.dart';
import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';

double _num(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? 0;
}

bool _bool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  return '${v ?? ''}'.toLowerCase() == 'true' || '$v' == '1';
}

/// The delivery charge of one shop of the basket (each shop's order is charged on its own).
class DeliveryChargeShop {
  final int? vendorId;
  final String shopName;
  final double? distanceKm; // null when the distance is not known
  final double amount;

  const DeliveryChargeShop({
    this.vendorId,
    required this.shopName,
    this.distanceKm,
    required this.amount,
  });

  factory DeliveryChargeShop.fromJson(Map<String, dynamic> json) {
    final known = _bool(json['distance_known']);
    return DeliveryChargeShop(
      vendorId: json['vendor_id'] is num ? (json['vendor_id'] as num).toInt() : int.tryParse('${json['vendor_id'] ?? ''}'),
      shopName: '${json['shop_name'] ?? ''}'.trim(),
      distanceKm: known && json['distance_km'] != null ? _num(json['distance_km']) : null,
      amount: _num(json['amount']),
    );
  }
}

/// `POST /delivery-charge/quote`: what the delivery will cost. Always the server's numbers
/// (`total`, `line`, `shops`); nothing is calculated in the app.
class DeliveryChargeQuote {
  final String deliveryType;
  final bool enabled;

  /// No address / point was known to the server: the charge is an estimate.
  final bool estimated;
  final List<DeliveryChargeShop> shops;
  final double total;

  /// The bill line (`label`, `amount`) to show; null when the charge is off.
  final String? lineLabel;
  final double? lineAmount;

  const DeliveryChargeQuote({
    required this.deliveryType,
    required this.enabled,
    required this.estimated,
    required this.shops,
    required this.total,
    this.lineLabel,
    this.lineAmount,
  });

  factory DeliveryChargeQuote.fromJson(Map<String, dynamic> json) {
    final line = json['line'];
    return DeliveryChargeQuote(
      deliveryType: '${json['delivery_type'] ?? 'normal'}',
      enabled: _bool(json['enabled']),
      estimated: _bool(json['estimated']),
      shops: (json['shops'] is List ? json['shops'] as List : const [])
          .whereType<Map>()
          .map((e) => DeliveryChargeShop.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      total: _num(json['total']),
      lineLabel: line is Map ? '${line['label'] ?? ''}'.trim() : null,
      lineAmount: line is Map ? _num(line['amount']) : null,
    );
  }

  /// There is a charge to show (the feature is on and the server gave a line).
  bool get hasCharge => enabled && lineAmount != null;
}

/// Calls `POST /delivery-charge/quote`. Used when the address changes and on the checkout page.
class DeliveryChargeApi {
  final ApiClient _client;

  DeliveryChargeApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  /// [deliveryType]: `normal`, `1_day` or `30_min`. The selected saved address (a signed-in
  /// customer) or the coordinates are sent; with neither, the server answers an estimate.
  /// Returns null when the server has no such API yet (older backend) or anything goes wrong:
  /// the bill still shows the cart's own lines.
  Future<DeliveryChargeQuote?> quote({
    required String deliveryType,
    int? addressId,
    double? latitude,
    double? longitude,
    List<int> variantIds = const [],
    String? guestToken,
  }) async {
    final ctx = DeliveryContext.instance;
    final body = <String, dynamic>{
      'delivery_type': deliveryType,
      if (addressId != null)
        'address_id': addressId
      else if (latitude != null && longitude != null) ...{
        'latitude': latitude,
        'longitude': longitude,
      } else if (ctx.latitude != null && ctx.longitude != null && ctx.serverAddressId == null) ...{
        'latitude': ctx.latitude,
        'longitude': ctx.longitude,
      },
      if (variantIds.isNotEmpty) 'variant_ids': variantIds.take(50).toList(),
      if (guestToken != null && guestToken.isNotEmpty) 'guest_token': guestToken,
    };

    try {
      final res = await _client.dio.post<dynamic>(
        '/delivery-charge/quote',
        data: body,
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
      final raw = res.data;
      if (res.statusCode == 200 && raw is Map && raw['success'] == true && raw['data'] is Map) {
        return DeliveryChargeQuote.fromJson(Map<String, dynamic>.from(raw['data'] as Map));
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
