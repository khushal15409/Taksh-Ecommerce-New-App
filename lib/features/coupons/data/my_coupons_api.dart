import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';

/// State of a coupon for this customer, as the server worked it out.
enum CouponStatus { active, upcoming, used, expired }

/// One coupon of Profile > My Coupons (`GET /api/coupons/mine`).
///
/// Only for showing: whether a code gives a discount is decided by the server
/// when it is applied in the cart.
class MyCoupon {
  final int id;
  final String code;
  final String? description;
  final bool isPercentage;
  final double discountValue;
  final double? maxDiscount;
  final double minCartValue;
  final DateTime? startAt;
  final DateTime? endAt;
  final CouponStatus status;
  final bool isPersonal;
  final int? usesLeft;

  const MyCoupon({
    required this.id,
    required this.code,
    this.description,
    required this.isPercentage,
    required this.discountValue,
    this.maxDiscount,
    required this.minCartValue,
    this.startAt,
    this.endAt,
    required this.status,
    this.isPersonal = false,
    this.usesLeft,
  });

  bool get isActive => status == CouponStatus.active;
  bool get isPast => status == CouponStatus.used || status == CouponStatus.expired;

  /// "₹100" or "12.5%" (no trailing zeros).
  String get amountText {
    final v = _plain(discountValue);
    return isPercentage ? '$v%' : '₹$v';
  }

  static String plainAmount(double v) => _plain(v);

  static String _plain(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    var s = v.toStringAsFixed(2);
    while (s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    return s.endsWith('.') ? s.substring(0, s.length - 1) : s;
  }

  static double _num(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0;
  }

  static DateTime? _date(dynamic v) {
    final s = v?.toString();
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s)?.toLocal();
  }

  static CouponStatus _status(dynamic v) {
    switch (v?.toString()) {
      case 'active':
        return CouponStatus.active;
      case 'upcoming':
        return CouponStatus.upcoming;
      case 'used':
        return CouponStatus.used;
      default:
        return CouponStatus.expired;
    }
  }

  /// Null when the entry has no code (never shown).
  static MyCoupon? fromJson(Map<String, dynamic> json) {
    final code = json['code']?.toString().trim() ?? '';
    if (code.isEmpty) return null;
    final desc = json['description']?.toString().trim();
    final max = json['max_discount_amount'];
    final uses = json['uses_left'];
    return MyCoupon(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: code,
      description: (desc == null || desc.isEmpty) ? null : desc,
      isPercentage: json['discount_type']?.toString() == 'percentage',
      discountValue: _num(json['discount_value']),
      maxDiscount: max == null ? null : _num(max),
      minCartValue: _num(json['min_cart_value']),
      startAt: _date(json['start_at']),
      endAt: _date(json['end_at']),
      status: _status(json['status']),
      isPersonal: json['is_personal'] == true,
      usesLeft: uses is num ? uses.toInt() : null,
    );
  }
}

class MyCouponsResult {
  final List<MyCoupon> coupons;
  final int activeCount;

  const MyCouponsResult(this.coupons, this.activeCount);
}

class MyCouponsApi {
  final ApiClient _client;

  MyCouponsApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  /// The customer's coupons: active first, then upcoming, then used / expired.
  Future<MyCouponsResult> fetch() async {
    final res = await _client.get(ApiConstants.myCoupons);
    final body = res.data;
    final data = body is Map ? body['data'] : null;
    final raw = data is Map ? data['coupons'] : null;
    final coupons = <MyCoupon>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          final c = MyCoupon.fromJson(e.cast<String, dynamic>());
          if (c != null) coupons.add(c);
        }
      }
    }
    // Keep the server's order but make sure active ones are on top.
    const rank = {
      CouponStatus.active: 0,
      CouponStatus.upcoming: 1,
      CouponStatus.used: 2,
      CouponStatus.expired: 3,
    };
    final ordered = [
      for (var i = 0; i < coupons.length; i++) (i, coupons[i]),
    ]..sort((a, b) {
        final r = rank[a.$2.status]!.compareTo(rank[b.$2.status]!);
        return r != 0 ? r : a.$1.compareTo(b.$1);
      });
    final list = [for (final e in ordered) e.$2];
    return MyCouponsResult(list, list.where((c) => c.isActive).length);
  }
}
