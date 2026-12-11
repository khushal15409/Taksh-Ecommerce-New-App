import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';

/// One offer popup set by admin (admin > Offers & Popups). All texts come from admin.
class OfferPopupData {
  final int id;

  /// first_month_free_delivery | first_order_discount | weekend_special |
  /// free_delivery_above | refer_friend
  final String theme;
  final String? badgeText;
  final String headline;
  final String? highlight;
  final String? subtitle;
  final String? note;
  final String? ctaLabel;

  /// shop | cart | refer | coupons | wallet | none
  final String ctaAction;
  final String? couponCode;

  /// once | daily | always
  final String frequency;

  /// Changes when admin edits the offer (a "once" popup then shows again).
  final String version;

  const OfferPopupData({
    required this.id,
    required this.theme,
    this.badgeText,
    required this.headline,
    this.highlight,
    this.subtitle,
    this.note,
    this.ctaLabel,
    this.ctaAction = 'shop',
    this.couponCode,
    this.frequency = 'daily',
    required this.version,
  });

  static String? _text(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  static OfferPopupData? fromJson(Map<String, dynamic> j) {
    final id = j['id'] is num ? (j['id'] as num).toInt() : int.tryParse('${j['id']}');
    final headline = _text(j['headline']);
    if (id == null || headline == null) return null;
    return OfferPopupData(
      id: id,
      theme: _text(j['theme']) ?? 'first_month_free_delivery',
      badgeText: _text(j['badge_text']),
      headline: headline,
      highlight: _text(j['highlight']),
      subtitle: _text(j['subtitle']),
      note: _text(j['note']),
      ctaLabel: _text(j['cta_label']),
      ctaAction: _text(j['cta_action']) ?? 'shop',
      couponCode: _text(j['coupon_code']),
      frequency: _text(j['frequency']) ?? 'daily',
      version: _text(j['version']) ?? '$id',
    );
  }
}

class OfferPopupApi {
  final ApiClient _client;

  OfferPopupApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  /// The live popups, best first. Empty on any error (a popup is never worth an error).
  Future<List<OfferPopupData>> fetch() async {
    try {
      final res = await _client.get(ApiConstants.offerPopups);
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      final list = data is Map ? data['offers'] : null;
      if (list is! List) return const [];
      return [
        for (final e in list)
          if (e is Map) OfferPopupData.fromJson(e.cast<String, dynamic>()),
      ].whereType<OfferPopupData>().toList();
    } catch (_) {
      return const [];
    }
  }
}
