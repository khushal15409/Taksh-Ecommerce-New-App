import 'dart:async';

import 'package:dio/dio.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';

/// Talks to `/api/go-live/*`. These calls only report availability; they never change anything.
///
/// - A server that does not have the Go Live API yet (older backend: 404 without the usual
///   `success` envelope) answers [GoLiveAnswer.notDeployed], so the app keeps working until the
///   backend is deployed. A real answer (even "not available") is never replaced by that.
/// - Anything else that goes wrong (no internet, timeout, 5xx, unreadable answer) throws
///   [GoLiveException]: the caller must NOT treat it as available.
/// - One-product / shop / pincode answers are cached for a short time and identical requests that
///   are in flight are shared, to stay far from the 60 requests a minute limit. Cart checks are
///   never cached (they must be fresh before checkout).
class GoLiveApi {
  final ApiClient _client;

  GoLiveApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  static final GoLiveApi shared = GoLiveApi();

  static const _ttl = Duration(seconds: 45);
  static const _maxPerMinute = 55; // the server allows 60
  static const maxBulk = 50;

  final Map<String, _Cached> _cache = {};
  final Map<String, Future<dynamic>> _inFlight = {};
  final List<DateTime> _sent = [];

  void clearCache() => _cache.clear();

  // ---- G1 ----------------------------------------------------------------

  /// `GET /go-live/pincode`. [pincode] must be six digits.
  Future<PincodeStatus?> checkPincode(String pincode) async {
    final data = await _call(
      'GET',
      '/go-live/pincode',
      query: {'pincode': pincode},
      cacheable: true,
    );
    if (data == null) return null; // not deployed
    return PincodeStatus.fromJson(data);
  }

  // ---- G2 / G3 -----------------------------------------------------------

  /// `GET /go-live/products/{id}` by PRODUCT id (not a variant id).
  Future<GoLiveAnswer> checkProduct(
    int productId, {
    String? pincode,
    int? addressId,
  }) async {
    final data = await _call(
      'GET',
      '/go-live/products/$productId',
      query: _where(pincode: pincode, addressId: addressId),
      cacheable: true,
      notFoundAsAnswer: true,
    );
    if (data == null) return const GoLiveAnswer.notDeployed();
    return GoLiveAnswer.fromJson(data);
  }

  /// `GET /go-live/vendors/{id}`; [deliveryType] is `normal`, `1_day` or `30_min`.
  Future<GoLiveAnswer> checkVendor(
    int vendorId, {
    String? pincode,
    int? addressId,
    String deliveryType = 'normal',
  }) async {
    final data = await _call(
      'GET',
      '/go-live/vendors/$vendorId',
      query: {
        ..._where(pincode: pincode, addressId: addressId),
        'delivery_type': deliveryType,
      },
      cacheable: true,
      notFoundAsAnswer: true,
    );
    if (data == null) return const GoLiveAnswer.notDeployed();
    return GoLiveAnswer.fromJson(data);
  }

  // ---- G4 ----------------------------------------------------------------

  /// `POST /go-live/products`: up to 50 `product_ids` OR `variant_ids` (never both). More than
  /// 50 are sent in several requests and merged.
  Future<GoLiveLines> checkProducts({
    List<int> productIds = const [],
    List<int> variantIds = const [],
    String? pincode,
    int? addressId,
  }) async {
    assert(productIds.isEmpty || variantIds.isEmpty,
        'Ask by product ids or by variant ids, not both');
    final byVariant = variantIds.isNotEmpty;
    final ids = (byVariant ? variantIds : productIds).toSet().toList();
    if (ids.isEmpty) return const GoLiveLines(allAvailable: true, lines: []);

    final lines = <GoLiveAnswer>[];
    var all = true;
    String? echoed;
    for (var i = 0; i < ids.length; i += maxBulk) {
      final chunk = ids.sublist(i, i + maxBulk > ids.length ? ids.length : i + maxBulk);
      final data = await _call(
        'POST',
        '/go-live/products',
        body: {
          ..._where(pincode: pincode, addressId: addressId),
          if (byVariant) 'variant_ids': chunk else 'product_ids': chunk,
        },
        cacheable: true,
      );
      if (data == null) return const GoLiveLines.notDeployed();
      final part = GoLiveLines.fromJson(data);
      lines.addAll(part.lines);
      all = all && part.allAvailable;
      echoed ??= part.pincode;
    }
    return GoLiveLines(pincode: echoed, allAvailable: all, lines: lines);
  }

  // ---- G5 ----------------------------------------------------------------

  /// `GET /go-live/cart`. A logged-in customer's cart is found by the token, a guest's by
  /// [guestToken] (and needs a [pincode]). Never cached.
  Future<GoLiveLines> checkCart({
    int? addressId,
    String? pincode,
    String? guestToken,
    String? deliveryType,
  }) async {
    final data = await _call(
      'GET',
      '/go-live/cart',
      query: {
        ..._where(pincode: pincode, addressId: addressId),
        if (guestToken != null && guestToken.isNotEmpty) 'guest_token': guestToken,
        if (deliveryType != null && deliveryType.isNotEmpty) 'delivery_type': deliveryType,
      },
    );
    if (data == null) return const GoLiveLines.notDeployed();
    return GoLiveLines.fromJson(data);
  }

  // ---- G6 ----------------------------------------------------------------

  Future<GoLivePincodePage> productPincodes(
    int productId, {
    int page = 1,
    int perPage = 20,
  }) async {
    final data = await _call(
      'GET',
      '/go-live/products/$productId/pincodes',
      query: {'page': page, 'per_page': perPage},
      cacheable: true,
    );
    return data == null ? const GoLivePincodePage() : GoLivePincodePage.fromJson(data);
  }

  Future<GoLivePincodePage> vendorPincodes(
    int vendorId, {
    int page = 1,
    int perPage = 20,
    String deliveryType = 'normal',
  }) async {
    final data = await _call(
      'GET',
      '/go-live/vendors/$vendorId/pincodes',
      query: {'page': page, 'per_page': perPage, 'delivery_type': deliveryType},
      cacheable: true,
    );
    return data == null ? const GoLivePincodePage() : GoLivePincodePage.fromJson(data);
  }

  // ---- plumbing ----------------------------------------------------------

  Map<String, dynamic> _where({String? pincode, int? addressId}) {
    // A typed / picked pincode is used as is; otherwise the customer's own address (needs token).
    if (pincode != null && pincode.isNotEmpty) return {'pincode': pincode};
    if (addressId != null) return {'address_id': addressId};
    return const {};
  }

  /// Returns the `data` map of a successful answer, or null when the server has no Go Live API.
  Future<Map<String, dynamic>?> _call(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    bool cacheable = false,
    bool notFoundAsAnswer = false,
  }) {
    final key = '$method $path ${query ?? ''} ${body ?? ''}';

    if (cacheable) {
      final hit = _cache[key];
      if (hit != null && DateTime.now().difference(hit.at) < _ttl) {
        return Future.value(hit.data);
      }
      final running = _inFlight[key];
      if (running != null) return running as Future<Map<String, dynamic>?>;
    }

    final future = _send(method, path, query, body, notFoundAsAnswer).then((data) {
      if (cacheable && data != null) {
        _cache[key] = _Cached(data, DateTime.now());
      }
      return data;
    }).whenComplete(() => _inFlight.remove(key));

    if (cacheable) _inFlight[key] = future;
    return future;
  }

  Future<Map<String, dynamic>?> _send(
    String method,
    String path,
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    bool notFoundAsAnswer,
  ) async {
    final now = DateTime.now();
    _sent.removeWhere((t) => now.difference(t) > const Duration(minutes: 1));
    if (_sent.length >= _maxPerMinute) {
      throw const GoLiveException('Too many checks. Please wait a moment and try again.');
    }
    _sent.add(now);

    final Response<dynamic> res;
    try {
      res = await _client.dio.request<dynamic>(
        path,
        queryParameters: (query == null || query.isEmpty) ? null : query,
        data: body,
        options: Options(
          method: method,
          // Every answer below 500 is read here: "not available" is a normal 200, and 404 /
          // 422 carry the message to show.
          validateStatus: (s) => s != null && s < 500,
        ),
      );
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw const GoLiveException('Request timed out. Please try again.');
        case DioExceptionType.connectionError:
          throw const GoLiveException('No internet connection.');
        default:
          throw const GoLiveException('Could not check availability. Please try again.');
      }
    } catch (_) {
      throw const GoLiveException('Could not check availability. Please try again.');
    }

    final status = res.statusCode ?? 0;
    final raw = res.data;
    final envelope = raw is Map && raw.containsKey('success');
    final message = raw is Map && raw['message'] != null ? raw['message'].toString() : null;

    if (status == 200 && envelope && raw['success'] == true) {
      final data = raw['data'];
      if (data is Map) return Map<String, dynamic>.from(data);
      throw const GoLiveException('Unexpected answer from the server.');
    }

    // The route does not exist on this server yet (no JSON envelope): older backend.
    if ((status == 404 || status == 405) && !envelope) return null;

    if (status == 404) {
      if (notFoundAsAnswer) {
        // Unknown product / shop: a "not available" answer carrying the server's message.
        return {
          'available': false,
          'code': path.contains('/vendors/') ? 'vendor_unavailable' : 'product_unavailable',
          'message': message ?? 'Not available.',
          'go_live_enforced': true,
        };
      }
      throw GoLiveException(message ?? 'Not found.');
    }
    if (status == 401) {
      throw const GoLiveException('Please log in again.');
    }
    if (status == 422) {
      throw GoLiveException(_firstValidationError(raw) ?? message ?? 'Please check the pincode.');
    }
    if (status == 429) {
      throw const GoLiveException('Too many checks. Please wait a moment and try again.');
    }
    throw GoLiveException(message ?? 'Could not check availability. Please try again.');
  }

  String? _firstValidationError(dynamic raw) {
    final data = raw is Map ? raw['data'] : null;
    final errors = data is Map ? data['errors'] : null;
    if (errors is Map) {
      for (final v in errors.values) {
        if (v is List && v.isNotEmpty) return v.first.toString();
      }
    }
    return null;
  }
}

class _Cached {
  final Map<String, dynamic> data;
  final DateTime at;
  const _Cached(this.data, this.at);
}
