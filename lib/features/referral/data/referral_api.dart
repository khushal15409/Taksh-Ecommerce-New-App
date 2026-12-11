import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/device/device_id.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/error/exceptions.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';

/// One friend this customer invited.
class ReferralEntry {
  final String name;
  final String? mobile;
  final String status; // rewarded | review | rejected
  final DateTime? date;
  final String? rewardText;

  const ReferralEntry({required this.name, this.mobile, required this.status, this.date, this.rewardText});

  factory ReferralEntry.fromJson(Map<String, dynamic> j) => ReferralEntry(
        name: j['name']?.toString() ?? '',
        mobile: j['mobile']?.toString(),
        status: j['status']?.toString() ?? 'review',
        date: DateTime.tryParse(j['date']?.toString() ?? '')?.toLocal(),
        rewardText: j['reward_text']?.toString(),
      );
}

/// GET /api/referral.
class ReferralInfo {
  final bool enabled;
  final String code;
  final String shareText;
  final String rewardKind; // coupon | points
  final String? rewardText;
  final String? friendRewardText;
  final int invited;
  final int rewarded;
  final int inReview;
  final List<ReferralEntry> referrals;
  final bool canApplyCode;

  const ReferralInfo({
    required this.enabled,
    this.code = '',
    this.shareText = '',
    this.rewardKind = 'coupon',
    this.rewardText,
    this.friendRewardText,
    this.invited = 0,
    this.rewarded = 0,
    this.inReview = 0,
    this.referrals = const [],
    this.canApplyCode = false,
  });

  static int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

  static String? _text(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  factory ReferralInfo.fromJson(Map<String, dynamic> j) {
    if (j['enabled'] != true) return const ReferralInfo(enabled: false);
    final stats = j['stats'] is Map ? (j['stats'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final list = j['referrals'] is List ? j['referrals'] as List : const [];
    return ReferralInfo(
      enabled: true,
      code: j['code']?.toString() ?? '',
      shareText: j['share_text']?.toString() ?? '',
      rewardKind: j['reward_kind']?.toString() ?? 'coupon',
      rewardText: _text(j['reward_text']),
      friendRewardText: _text(j['friend_reward_text']),
      invited: _int(stats['invited']),
      rewarded: _int(stats['rewarded']),
      inReview: _int(stats['in_review']),
      referrals: [
        for (final e in list)
          if (e is Map) ReferralEntry.fromJson(e.cast<String, dynamic>()),
      ],
      canApplyCode: j['can_apply_code'] == true,
    );
  }
}

class ReferralApi {
  final ApiClient _client;

  ReferralApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  Map<String, dynamic>? _data(Response res) {
    final body = res.data;
    final data = body is Map ? body['data'] : null;
    return data is Map ? data.cast<String, dynamic>() : null;
  }

  Future<ReferralInfo> fetch() async {
    final res = await _client.get(ApiConstants.referral);
    final data = _data(res);
    return data == null ? const ReferralInfo(enabled: false) : ReferralInfo.fromJson(data);
  }

  /// Is refer & earn on? false on any error (the login box simply stays hidden).
  Future<bool> isEnabled() async {
    try {
      final res = await _client.get(ApiConstants.referralStatus);
      return _data(res)?['enabled'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Applies a friend's code after login. Returns (ok, message).
  Future<({bool ok, String? message})> apply(String code) async {
    try {
      final res = await _client.post(
        ApiConstants.referralApply,
        data: {'code': code.trim().toUpperCase(), 'device_id': await DeviceId.get()},
      );
      final body = res.data;
      return (ok: true, message: body is Map ? body['message']?.toString() : null);
    } on AppException catch (e) {
      // ApiClient turns the server's 422 into an AppException with its message.
      final m = e.message.trim();
      return (ok: false, message: m.isEmpty ? null : m);
    } catch (_) {
      return (ok: false, message: null);
    }
  }
}

/// A referral code typed on the login screen, sent with the OTP verification,
/// and the server's answer, shown once the home screen opens.
class PendingReferral {
  PendingReferral._();

  static String? code;
  static ({bool ok, String message})? _result;

  static void setResult(dynamic referral) {
    if (referral is Map && referral['message'] != null) {
      _result = (ok: referral['ok'] == true, message: referral['message'].toString());
    }
    code = null;
  }

  /// Shows the result of the referral code sent at login (once).
  static void showResultIfAny(BuildContext context) {
    final r = _result;
    if (r == null) return;
    _result = null;
    if (r.ok) {
      AppToast.success(context, r.message);
    } else {
      AppToast.warning(context, r.message);
    }
  }
}
