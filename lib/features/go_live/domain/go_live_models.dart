/// Answers of the Go Live API (`/api/go-live/...`). They only REPORT availability: the app
/// enforces them on Add to cart, Buy now and Checkout. Everything is read defensively: a field
/// that is missing never throws, and an unreadable `available` counts as NOT available.

bool _bool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().trim().toLowerCase();
  return s == 'true' || s == '1';
}

int? _int(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '');
}

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// One availability verdict (a pincode flow, a product, a shop, or a cart / list line).
class GoLiveAnswer {
  final bool available;

  /// null, or `pincode_not_live`, `vendor_not_selling_here`, `quick_not_serviceable`,
  /// `product_unavailable`, `vendor_unavailable`, `invalid_pincode`.
  final String? code;
  final String message;

  /// false until at least one pincode is live for the flow: only the old rules answer then.
  final bool goLiveEnforced;

  /// `normal` or `30_min`.
  final String deliveryType;

  final int? productId;
  final int? variantId;
  final int? vendorId;
  final int? cartItemId;
  final String? pincode;

  /// The server does not have the Go Live API yet (older backend). Nothing was checked.
  final bool notDeployed;

  const GoLiveAnswer({
    required this.available,
    this.code,
    this.message = '',
    this.goLiveEnforced = false,
    this.deliveryType = 'normal',
    this.productId,
    this.variantId,
    this.vendorId,
    this.cartItemId,
    this.pincode,
    this.notDeployed = false,
  });

  /// Returned while the backend has no Go Live API: the old backend rules still apply there.
  const GoLiveAnswer.notDeployed()
      : available = true,
        code = null,
        message = '',
        goLiveEnforced = false,
        deliveryType = 'normal',
        productId = null,
        variantId = null,
        vendorId = null,
        cartItemId = null,
        pincode = null,
        notDeployed = true;

  factory GoLiveAnswer.fromJson(Map<String, dynamic> json) => GoLiveAnswer(
        available: _bool(json['available']),
        code: _str(json['code']),
        message: _str(json['message']) ?? '',
        goLiveEnforced: _bool(json['go_live_enforced']),
        deliveryType: _str(json['delivery_type']) ?? 'normal',
        productId: _int(json['product_id']),
        variantId: _int(json['product_variant_id'] ?? json['variant_id']),
        vendorId: _int(json['vendor_id']),
        cartItemId: _int(json['cart_item_id']),
        pincode: _str(json['pincode']),
      );

  bool get isQuick => deliveryType == '30_min';

  /// "Try another pincode" makes sense when the place (not the product) is the problem.
  bool get isLocationProblem =>
      code == 'pincode_not_live' ||
      code == 'vendor_not_selling_here' ||
      code == 'quick_not_serviceable' ||
      code == 'invalid_pincode';
}

/// `GET /go-live/pincode`: Standard and Quick answered separately (read `available`, not `live`).
class PincodeStatus {
  final String pincode;
  final GoLiveAnswer standard;
  final GoLiveAnswer quick;

  const PincodeStatus({
    required this.pincode,
    required this.standard,
    required this.quick,
  });

  factory PincodeStatus.fromJson(Map<String, dynamic> json) => PincodeStatus(
        pincode: _str(json['pincode']) ?? '',
        standard: GoLiveAnswer.fromJson(_map(json['standard'])),
        quick: GoLiveAnswer.fromJson(_map(json['quick'])),
      );
}

/// `POST /go-live/products` and `GET /go-live/cart`: one verdict per line.
class GoLiveLines {
  final String? pincode;
  final bool allAvailable;
  final List<GoLiveAnswer> lines;
  final bool notDeployed;

  const GoLiveLines({
    this.pincode,
    required this.allAvailable,
    required this.lines,
    this.notDeployed = false,
  });

  const GoLiveLines.notDeployed()
      : pincode = null,
        allAvailable = true,
        lines = const [],
        notDeployed = true;

  factory GoLiveLines.fromJson(Map<String, dynamic> json) {
    final lines = (json['lines'] is List ? json['lines'] as List : const [])
        .whereType<Map>()
        .map((e) => GoLiveAnswer.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
    return GoLiveLines(
      pincode: _str(json['pincode']),
      allAvailable: _bool(json['all_available']),
      lines: lines,
    );
  }

  /// An empty list is an empty cart / nothing asked, never "something is available".
  bool get isEmpty => lines.isEmpty;

  /// Checkout must stop: there are lines and at least one is not available.
  bool get blocksCheckout =>
      !notDeployed && lines.isNotEmpty && (!allAvailable || lines.any((l) => !l.available));

  List<GoLiveAnswer> get unavailable =>
      lines.where((l) => !l.available).toList(growable: false);

  GoLiveAnswer? forVariant(int variantId) {
    for (final l in lines) {
      if (l.variantId == variantId) return l;
    }
    return null;
  }

  GoLiveAnswer? forProduct(int productId) {
    for (final l in lines) {
      if (l.productId == productId) return l;
    }
    return null;
  }

  GoLiveAnswer? forCartItem(int cartItemId) {
    for (final l in lines) {
      if (l.cartItemId == cartItemId) return l;
    }
    return null;
  }
}

/// A pincode the customer can switch to ("Try another pincode").
class GoLivePincode {
  final String pincode;
  final String? area; // may be null

  const GoLivePincode({required this.pincode, this.area});

  factory GoLivePincode.fromJson(Map<String, dynamic> json) => GoLivePincode(
        pincode: _str(json['pincode']) ?? '',
        area: _str(json['area']),
      );
}

class GoLivePincodePage {
  final bool goLiveEnforced;
  final String deliveryType;
  final List<GoLivePincode> pincodes;
  final int currentPage;
  final int lastPage;
  final int total;

  const GoLivePincodePage({
    this.goLiveEnforced = false,
    this.deliveryType = 'normal',
    this.pincodes = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  factory GoLivePincodePage.fromJson(Map<String, dynamic> json) {
    final pg = _map(json['pagination']);
    return GoLivePincodePage(
      goLiveEnforced: _bool(json['go_live_enforced']),
      deliveryType: _str(json['delivery_type']) ?? 'normal',
      pincodes: (json['pincodes'] is List ? json['pincodes'] as List : const [])
          .whereType<Map>()
          .map((e) => GoLivePincode.fromJson(Map<String, dynamic>.from(e)))
          .where((p) => p.pincode.isNotEmpty)
          .toList(growable: false),
      currentPage: _int(pg['current_page']) ?? 1,
      lastPage: _int(pg['last_page']) ?? 1,
      total: _int(pg['total']) ?? 0,
    );
  }

  bool get hasMore => currentPage < lastPage;
}

/// Thrown when availability could not be checked (network, timeout, server error, bad answer).
/// This is NOT "unavailable": callers show [message] with a retry and do not let the action through.
class GoLiveException implements Exception {
  final String message;
  const GoLiveException(this.message);

  @override
  String toString() => 'GoLiveException: $message';
}
