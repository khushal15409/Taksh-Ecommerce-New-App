import 'package:taksh_e_commerce/core/analytics/meta_events.dart';
import 'dart:async';
import 'dart:convert';

import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/utils/secure_store.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/cart/data/models/cart_item_model.dart';
import 'package:taksh_e_commerce/features/cart/data/models/cart_model.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/add_to_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/apply_coupon.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/clear_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/get_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/remove_coupon.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/update_cart_item.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/services/variant_cache_service.dart';

/// Cubit for managing cart state.
///
/// The backend exposes separate carts per delivery mode, so this cubit keeps
/// quick (`30_min`) and standard (`normal`) buckets internally. It still emits
/// a merged cart so app-wide consumers like the badge and add-to-cart widgets
/// keep working without needing separate state trees.
class CartCubit extends Cubit<CartState> {
  final GetCart getCart;
  final AddToCart addToCart;
  final UpdateCartItem updateCartItem;
  final RemoveFromCart removeFromCart;
  final ClearCart clearCart;
  final ApplyCoupon _applyCoupon;
  final RemoveCoupon _removeCoupon;
  final SecureStore secureStore;
  final SharedPreferences sharedPreferences;

  static const _legacyCartCacheKey = 'cached_cart';
  static const _standardCartCacheKey = 'cached_cart_standard';
  static const _quickCartCacheKey = 'cached_cart_quick';

  static const deliveryTypeStandard = 'normal';
  static const deliveryTypeExpress = '30_min';

  final Map<String, Cart> _cartsByDeliveryType = {
    deliveryTypeStandard: Cart.empty(),
    deliveryTypeExpress: Cart.empty(),
  };

  String _activeDeliveryType = deliveryTypeStandard;
  String? _guestToken;
  Cart? _lastKnownCart;

  CartCubit({
    required this.getCart,
    required this.addToCart,
    required this.updateCartItem,
    required this.removeFromCart,
    required this.clearCart,
    required ApplyCoupon applyCoupon,
    required RemoveCoupon removeCoupon,
    required this.secureStore,
    required this.sharedPreferences,
  }) : _applyCoupon = applyCoupon,
       _removeCoupon = removeCoupon,
       super(const CartInitial()) {
    _loadCachedCart();
    _seenAddressId = DeliveryContext.instance.addressId;
    DeliveryContext.instance.addListener(_onDeliveryContextChanged);
  }

  // ---- the selected address changed: the delivery charge belongs to it ------------------

  String? _seenAddressId;
  Timer? _addressRefreshTimer;

  void _onDeliveryContextChanged() {
    final id = DeliveryContext.instance.addressId;
    if (id == _seenAddressId) return;
    _seenAddressId = id;
    // Wait a moment: the address screens can emit several states for one choice.
    _addressRefreshTimer?.cancel();
    _addressRefreshTimer = Timer(const Duration(milliseconds: 400), _refreshForAddress);
  }

  /// Fetches both carts again with the new address (the server prices the delivery for it).
  /// Silent: no loading state, the carts just update. Guests have no saved addresses.
  Future<void> _refreshForAddress() async {
    if (isClosed || _lastKnownCart == null || _lastKnownCart!.isEmpty) return;
    final token = await secureStore.getToken();
    if (token == null || token.isEmpty || isClosed) return;

    await _fetchAndStoreDeliveryBucket(deliveryTypeStandard);
    if (isClosed) return;
    await _fetchAndStoreDeliveryBucket(deliveryTypeExpress);
    if (isClosed) return;
    emit(CartLoaded(_lastKnownCart ?? Cart.empty()));
  }

  @override
  Future<void> close() {
    _addressRefreshTimer?.cancel();
    DeliveryContext.instance.removeListener(_onDeliveryContextChanged);
    return super.close();
  }

  String? get guestToken => _guestToken;

  String get activeDeliveryType => _activeDeliveryType;

  Cart? get lastKnownCart => _lastKnownCart;

  Cart get standardCart => cartForDeliveryType(deliveryTypeStandard);

  Cart get quickCart => cartForDeliveryType(deliveryTypeExpress);

  Cart cartForDeliveryType(String deliveryType) {
    final normalizedDeliveryType = _normalizeDeliveryType(deliveryType);
    return _cartsByDeliveryType[normalizedDeliveryType] ?? Cart.empty();
  }

  static bool matchesDeliveryType(CartItem item, String deliveryType) {
    final isExpress = deliveryType == deliveryTypeExpress;
    return isExpress ? item.isExpress30 == true : item.isExpress30 != true;
  }

  static String deliveryTypeForItem(CartItem item) =>
      item.isExpress30 == true ? deliveryTypeExpress : deliveryTypeStandard;

  void _loadCachedCart() {
    if (isClosed) return;

    var hasCachedCart = _restoreCachedCartForType(deliveryTypeStandard);
    hasCachedCart = _restoreCachedCartForType(deliveryTypeExpress) ||
        hasCachedCart;

    if (!hasCachedCart) {
      final raw = sharedPreferences.getString(_legacyCartCacheKey);
      if (raw != null) {
        try {
          final json = jsonDecode(raw) as Map<String, dynamic>;
          final cart = CartModel.fromJson(json);
          _storeCart(
            _normalizeDeliveryType(cart.deliveryChargeCode),
            cart,
            persist: true,
          );
          hasCachedCart = true;
        } catch (_) {
          // Ignore corrupted legacy cache. Remote fetch will refresh it.
        }
      }
    }

    _refreshMergedCart();
    if (hasCachedCart && _lastKnownCart != null && _lastKnownCart!.isNotEmpty) {
      emit(CartLoaded(_lastKnownCart!));
    }
  }

  bool _restoreCachedCartForType(String deliveryType) {
    final raw = sharedPreferences.getString(_cacheKeyForDeliveryType(deliveryType));
    if (raw == null) return false;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final cart = CartModel.fromJson(json);
      _storeCart(deliveryType, cart, persist: false);
      return true;
    } catch (_) {
      return false;
    }
  }

  void _cacheCart(String deliveryType, Cart cart) {
    try {
      final model = cart is CartModel
          ? cart
          : CartModel(
              itemModels: cart.items
                  .map(
                    (item) => CartItemModel(
                      id: item.id,
                      productVariantId: item.productVariantId,
                      productName: item.productName,
                      sku: item.sku,
                      price: item.price,
                      qty: item.qty,
                      total: item.total,
                      image: item.image,
                      variantName: item.variantName,
                      productId: item.productId,
                      isExpress30: item.isExpress30,
                      vendorId: item.vendorId,
                      vendorName: item.vendorName,
                    ),
                  )
                  .toList(),
              total: cart.total,
              guestToken: cart.guestToken,
              extraCharges: cart.extraCharges,
              deliveryChargeCode: cart.deliveryChargeCode,
              deliveryEstimatedMinutes: cart.deliveryEstimatedMinutes,
              deliveryChargePrice: cart.deliveryChargePrice,
              totalWithDelivery: cart.totalWithDelivery,
              delivery: cart.delivery,
            );

      sharedPreferences.remove(_legacyCartCacheKey);
      sharedPreferences.setString(
        _cacheKeyForDeliveryType(deliveryType),
        jsonEncode(model.toJson()),
      );
    } catch (_) {
      // Best-effort caching only.
    }
  }

  void _clearCartCache({String? deliveryType}) {
    if (deliveryType == null) {
      sharedPreferences.remove(_legacyCartCacheKey);
      sharedPreferences.remove(_standardCartCacheKey);
      sharedPreferences.remove(_quickCartCacheKey);
      return;
    }

    sharedPreferences.remove(_cacheKeyForDeliveryType(deliveryType));
  }

  bool _isExpressType(String deliveryType) =>
      deliveryType == deliveryTypeExpress;

  String _normalizeDeliveryType(String? deliveryType) =>
      deliveryType == deliveryTypeExpress
      ? deliveryTypeExpress
      : deliveryTypeStandard;

  String _cacheKeyForDeliveryType(String deliveryType) =>
      _normalizeDeliveryType(deliveryType) == deliveryTypeExpress
      ? _quickCartCacheKey
      : _standardCartCacheKey;

  String? _deliveryTypeForCartItemId(int cartItemId) {
    for (final entry in _cartsByDeliveryType.entries) {
      final hasItem = entry.value.items.any((item) => item.id == cartItemId);
      if (hasItem) {
        return entry.key;
      }
    }

    return null;
  }

  CartItem _copyCartItemWithDeliveryType(CartItem item, String deliveryType) {
    final isExpress = _isExpressType(deliveryType);
    if (item.isExpress30 == isExpress) {
      return item;
    }

    return CartItem(
      id: item.id,
      productVariantId: item.productVariantId,
      productName: item.productName,
      sku: item.sku,
      price: item.price,
      qty: item.qty,
      total: item.total,
      image: item.image,
      variantName: item.variantName,
      productId: item.productId,
      isExpress30: isExpress,
      vendorId: item.vendorId,
      vendorName: item.vendorName,
    );
  }

  CartItem _applyVariantLabel(CartItem item) {
    final cached = VariantCacheService.instance.getVariantLabel(
      item.productVariantId,
    );
    if (cached == null || cached == item.variantName) {
      return item;
    }
    return item.withVariantName(cached);
  }

  Cart _normalizeCartForDeliveryType(Cart cart, String deliveryType) {
    final resolvedDeliveryType = _isExpressType(cart.deliveryChargeCode ?? '')
        ? deliveryTypeExpress
        : _normalizeDeliveryType(deliveryType);

    final items = cart.items
        .map((item) => _copyCartItemWithDeliveryType(item, resolvedDeliveryType))
        .map(_applyVariantLabel)
        .toList();

    return Cart(
      items: items,
      total: cart.total,
      guestToken: cart.guestToken ?? _guestToken,
      extraCharges: cart.extraCharges,
      deliveryChargeCode:
          cart.deliveryChargeCode ?? (items.isNotEmpty ? resolvedDeliveryType : null),
      deliveryEstimatedMinutes: cart.deliveryEstimatedMinutes,
      deliveryChargePrice: cart.deliveryChargePrice,
      totalWithDelivery: cart.totalWithDelivery,
      delivery: cart.delivery,
    );
  }

  /// Estimated when any bucket's delivery charge is only an estimate; enabled when any is on.
  CartDelivery? _mergedDelivery() {
    final parts = [quickCart.delivery, standardCart.delivery].whereType<CartDelivery>().toList();
    if (parts.isEmpty) return null;
    return CartDelivery(
      enabled: parts.any((d) => d.enabled),
      estimated: parts.any((d) => d.enabled && d.estimated),
      addressId: parts.first.addressId,
    );
  }

  Cart _metadataCartForMergedState() {
    final activeCart = cartForDeliveryType(_activeDeliveryType);
    if (activeCart.isNotEmpty) {
      return activeCart;
    }
    if (quickCart.isNotEmpty) {
      return quickCart;
    }
    if (standardCart.isNotEmpty) {
      return standardCart;
    }
    return activeCart;
  }

  Cart _buildMergedCart() {
    final mergedItems = <CartItem>[
      ...quickCart.items,
      ...standardCart.items,
    ];
    final total = quickCart.total + standardCart.total;
    final detailCart = _metadataCartForMergedState();
    final totalWithDelivery =
        (quickCart.totalWithDelivery ?? quickCart.total) +
        (standardCart.totalWithDelivery ?? standardCart.total);

    return Cart(
      items: mergedItems,
      total: total,
      guestToken: _guestToken ??
          detailCart.guestToken ??
          quickCart.guestToken ??
          standardCart.guestToken,
      // Each bucket is ordered separately and carries its own fees (platform fee, quick
      // delivery fee, coupon), and `totalWithDelivery` above already sums both buckets,
      // so the charges shown must be both buckets' charges too (not just one bucket's).
      extraCharges: [...quickCart.extraCharges, ...standardCart.extraCharges],
      deliveryChargeCode: detailCart.deliveryChargeCode,
      deliveryEstimatedMinutes: detailCart.deliveryEstimatedMinutes,
      deliveryChargePrice: detailCart.deliveryChargePrice,
      totalWithDelivery: mergedItems.isNotEmpty ? totalWithDelivery : null,
      delivery: _mergedDelivery(),
    );
  }

  void _refreshMergedCart() {
    _lastKnownCart = _buildMergedCart();
  }

  void _saveGuestTokenIfPresent(String? token) {
    if (token == null) return;
    _guestToken = token;
    secureStore.saveGuestToken(token);
  }

  void _storeCart(
    String deliveryType,
    Cart cart, {
    bool persist = true,
  }) {
    final normalizedDeliveryType = _normalizeDeliveryType(deliveryType);
    final normalizedCart = _normalizeCartForDeliveryType(
      cart,
      normalizedDeliveryType,
    );
    _cartsByDeliveryType[normalizedDeliveryType] = normalizedCart;
    _refreshMergedCart();
    if (persist) {
      _cacheCart(normalizedDeliveryType, normalizedCart);
    }
  }

  Future<String?> _fetchAndStoreDeliveryBucket(
    String deliveryType, {
    String? guestToken,
  }) async {
    final result = await getCart(
      GetCartParams(
        guestToken: guestToken,
        deliveryType: _normalizeDeliveryType(deliveryType),
      ),
    );

    if (isClosed) return 'closed';

    String? failureMessage;
    result.fold((failure) {
      failureMessage = failure.message;
    }, (cart) {
      _saveGuestTokenIfPresent(cart.guestToken);
      _storeCart(deliveryType, cart);
    });

    return failureMessage;
  }

  /// Stores the bucket a cart change (add / update / remove) answered with. The server
  /// returns the whole bucket in that answer, priced exactly as GET cart prices it (same
  /// delivery type and address), so it is used as is and the cart is not fetched again
  /// (that second request made every "+" tap twice as slow). When the answer does not
  /// look like the changed bucket ([looksComplete] is false, e.g. an older server that
  /// sends no cart), the bucket is fetched as before.
  Future<String?> _storeChangeAnswer(
    String deliveryType,
    Cart cart, {
    required bool Function(Cart cart) looksComplete,
  }) async {
    if (looksComplete(cart)) {
      _storeCart(deliveryType, cart);
      return null;
    }
    return _fetchAndStoreDeliveryBucket(deliveryType);
  }

  Future<void> setGuestToken(String? token) async {
    _guestToken = token;
    if (token != null) {
      await secureStore.saveGuestToken(token);
    } else {
      await secureStore.clearGuestToken();
    }
  }

  Future<void> loadPersistedGuestToken() async {
    _guestToken = await secureStore.getGuestToken();
  }

  Future<void> fetchCart({
    bool withGuestToken = false,
    String? deliveryType,
  }) async {
    if (isClosed) return;
    emit(CartLoading(previousCart: _lastKnownCart));

    final token = withGuestToken ? _guestToken : null;
    final resolvedDeliveryType =
        _normalizeDeliveryType(deliveryType ?? _activeDeliveryType);
    _activeDeliveryType = resolvedDeliveryType;

    final failureMessage = await _fetchAndStoreDeliveryBucket(
      resolvedDeliveryType,
      guestToken: token,
    );

    if (isClosed) return;

    if (failureMessage != null && failureMessage != 'closed') {
      emit(CartError(failureMessage));
      return;
    }

    emit(CartLoaded(_lastKnownCart ?? Cart.empty()));
  }

  Future<void> fetchAllCarts({bool withGuestToken = false}) async {
    if (isClosed) return;
    emit(CartLoading(previousCart: _lastKnownCart));

    final token = withGuestToken ? _guestToken : null;
    final standardFailure = await _fetchAndStoreDeliveryBucket(
      deliveryTypeStandard,
      guestToken: token,
    );
    if (isClosed) return;

    final quickFailure = await _fetchAndStoreDeliveryBucket(
      deliveryTypeExpress,
      guestToken: token,
    );
    if (isClosed) return;

    if (_lastKnownCart != null &&
        (standardFailure == null || quickFailure == null)) {
      emit(CartLoaded(_lastKnownCart!));
      return;
    }

    final failures = [standardFailure, quickFailure]
        .whereType<String>()
        .where((message) => message != 'closed')
        .toList();
    if (failures.isNotEmpty) {
      emit(CartError(failures.first));
      return;
    }

    emit(CartLoaded(_lastKnownCart ?? Cart.empty()));
  }

  Future<void> syncGuestCartAfterLogin() async {
    await fetchAllCarts(withGuestToken: true);
    await setGuestToken(null);
  }

  Future<void> addItemToCart({
    required int productVariantId,
    required int qty,
    String? deliveryType,
  }) =>
      _endBusyOnError(() => _addItemToCart(
            productVariantId: productVariantId,
            qty: qty,
            deliveryType: deliveryType,
          ));

  /// Runs one cart change. Should anything unexpected throw on the way (after
  /// the "adding / updating / removing" state was emitted), that busy state is
  /// ended with the last known cart, so no add / quantity button keeps
  /// spinning forever (the server may well have applied the change: the cart
  /// is fetched again to show it).
  Future<void> _endBusyOnError(Future<void> Function() change) async {
    try {
      await change();
    } catch (error, stack) {
      debugPrint('CartCubit: cart change failed unexpectedly: $error\n$stack');
      if (isClosed) return;
      emit(CartLoaded(_lastKnownCart ?? Cart.empty()));
      try {
        await _fetchAndStoreDeliveryBucket(_activeDeliveryType);
        if (!isClosed) emit(CartLoaded(_lastKnownCart ?? Cart.empty()));
      } catch (_) {
        // Keep the last known cart.
      }
    }
  }

  Future<void> _addItemToCart({
    required int productVariantId,
    required int qty,
    String? deliveryType,
  }) async {
    if (isClosed) return;

    final resolvedDeliveryType =
        _normalizeDeliveryType(deliveryType ?? _activeDeliveryType);
    _activeDeliveryType = resolvedDeliveryType;

    emit(
      AddingToCart(
        currentCart: _lastKnownCart,
        productVariantId: productVariantId,
        deliveryType: resolvedDeliveryType,
      ),
    );

    final result = await addToCart(
      AddToCartParams(
        productVariantId: productVariantId,
        qty: qty,
        guestToken: _guestToken,
        deliveryType: resolvedDeliveryType,
      ),
    );

    if (isClosed) return;

    await result.fold((failure) async {
      emit(CartError(failure.message));
    }, (cart) async {
      _saveGuestTokenIfPresent(cart.guestToken);
      final refreshFailure = await _storeChangeAnswer(
        resolvedDeliveryType,
        cart,
        // The added product must be in the answer.
        looksComplete: (c) =>
            c.items.any((item) => item.productVariantId == productVariantId),
      );
      if (isClosed) return;
      if (refreshFailure != null && refreshFailure != 'closed') {
        emit(CartError(refreshFailure));
        return;
      }

      final mergedCart = _lastKnownCart ?? Cart.empty();
      _logMetaAddToCart(mergedCart, productVariantId, qty);
      emit(CartOperationSuccess(mergedCart, 'Item added to cart'));
      emit(CartLoaded(mergedCart));
    });
  }

  /// Meta "added to cart" (does nothing unless admin > Meta SDK is on; never throws).
  void _logMetaAddToCart(Cart cart, int productVariantId, int qty) {
    try {
      CartItem? line;
      for (final item in cart.items) {
        if (item.productVariantId == productVariantId) {
          line = item;
          break;
        }
      }
      MetaEvents.instance.addToCart(
        id: '${line?.productId ?? productVariantId}',
        price: double.tryParse(line?.price ?? '') ?? 0,
        qty: qty,
      );
    } catch (_) {}
  }

  /// Forgets everything kept for the previous session: the in-memory carts, the merged
  /// cart and the cached copies in SharedPreferences, so another account (or a guest)
  /// never sees them. Called when the user logs out / is unauthenticated. The guest cart
  /// token is kept: guest carts live on the server under that token.
  void resetForUserChange() {
    if (isClosed) return;

    _updatingCartItemIds.clear();
    for (final deliveryType in _cartsByDeliveryType.keys.toList()) {
      _cartsByDeliveryType[deliveryType] = Cart.empty();
    }
    _activeDeliveryType = deliveryTypeStandard;
    _clearCartCache();
    _refreshMergedCart();

    emit(const CartInitial());
  }

  bool _couponRequestInFlight = false;

  /// Applies [code] to the cart of [deliveryType]. The server validates the coupon and
  /// returns the cart with its discount; nothing is calculated here. Returns null on
  /// success, or the message to show the customer (invalid, expired, exhausted,
  /// minimum cart value not met, no connection...). A second call while one is still
  /// running is ignored, so repeated taps cannot send the request twice.
  Future<String?> applyCoupon(String code, {String? deliveryType}) {
    return _changeCoupon(
      deliveryType,
      (type) => _applyCoupon(
        ApplyCouponParams(
          couponCode: code.trim(),
          guestToken: _guestToken,
          deliveryType: type,
        ),
      ),
    );
  }

  /// Removes the coupon from the cart of [deliveryType]; same contract as [applyCoupon].
  Future<String?> removeCoupon({String? deliveryType}) {
    return _changeCoupon(
      deliveryType,
      (type) => _removeCoupon(
        RemoveCouponParams(guestToken: _guestToken, deliveryType: type),
      ),
    );
  }

  Future<String?> _changeCoupon(
    String? deliveryType,
    ResultFuture<Cart> Function(String deliveryType) request,
  ) async {
    if (isClosed || _couponRequestInFlight) return null;

    _couponRequestInFlight = true;
    try {
      final resolvedDeliveryType = _normalizeDeliveryType(
        deliveryType ?? _activeDeliveryType,
      );
      final result = await request(resolvedDeliveryType);
      if (isClosed) return null;

      String? message;
      result.fold((failure) {
        message = failure.message;
      }, (cart) {
        _saveGuestTokenIfPresent(cart.guestToken);
        _storeCart(resolvedDeliveryType, cart);
        emit(CartLoaded(_lastKnownCart ?? Cart.empty()));
      });
      return message;
    } finally {
      _couponRequestInFlight = false;
    }
  }

  /// Cart lines whose quantity update is still in flight.
  final Set<int> _updatingCartItemIds = <int>{};

  /// Changes a line's quantity. A tap on a line whose previous update has not
  /// finished yet is ignored, so quick repeated taps cannot send overlapping
  /// updates computed from a stale quantity or interleave their states.
  Future<void> updateItem({
    required int cartItemId,
    required int qty,
    String? deliveryType,
  }) async {
    if (isClosed || !_updatingCartItemIds.add(cartItemId)) return;
    try {
      await _endBusyOnError(() => _updateItem(
        cartItemId: cartItemId,
        qty: qty,
        deliveryType: deliveryType,
      ));
    } finally {
      _updatingCartItemIds.remove(cartItemId);
    }
  }

  Future<void> _updateItem({
    required int cartItemId,
    required int qty,
    String? deliveryType,
  }) async {
    if (isClosed) return;
    emit(UpdatingCartItem(currentCart: _lastKnownCart, cartItemId: cartItemId));

    final resolvedDeliveryType = _normalizeDeliveryType(
      deliveryType ?? _deliveryTypeForCartItemId(cartItemId) ?? _activeDeliveryType,
    );
    _activeDeliveryType = resolvedDeliveryType;

    final result = await updateCartItem(
      UpdateCartItemParams(
        cartItemId: cartItemId,
        qty: qty,
        guestToken: _guestToken,
        deliveryType: resolvedDeliveryType,
      ),
    );

    if (isClosed) return;

    await result.fold((failure) async {
      emit(CartError(failure.message));
    }, (cart) async {
      _saveGuestTokenIfPresent(cart.guestToken);
      final refreshFailure = await _storeChangeAnswer(
        resolvedDeliveryType,
        cart,
        // The changed line must be in the answer with its new quantity.
        looksComplete: (c) =>
            c.items.any((item) => item.id == cartItemId && item.qty == qty),
      );
      if (isClosed) return;
      if (refreshFailure != null && refreshFailure != 'closed') {
        emit(CartError(refreshFailure));
        return;
      }

      final mergedCart = _lastKnownCart ?? Cart.empty();
      emit(CartOperationSuccess(mergedCart, 'Cart updated'));
      emit(CartLoaded(mergedCart));
    });
  }

  Future<void> removeItem(int itemId, {String? deliveryType}) =>
      _endBusyOnError(() => _removeItem(itemId, deliveryType: deliveryType));

  Future<void> _removeItem(int itemId, {String? deliveryType}) async {
    if (isClosed) return;
    emit(RemovingFromCart(currentCart: _lastKnownCart, cartItemId: itemId));

    final resolvedDeliveryType = _normalizeDeliveryType(
      deliveryType ?? _deliveryTypeForCartItemId(itemId) ?? _activeDeliveryType,
    );
    _activeDeliveryType = resolvedDeliveryType;

    final result = await removeFromCart(
      RemoveFromCartParams(
        itemId: itemId,
        guestToken: _guestToken,
        deliveryType: resolvedDeliveryType,
      ),
    );

    if (isClosed) return;

    await result.fold((failure) async {
      emit(CartError(failure.message));
    }, (cart) async {
      _saveGuestTokenIfPresent(cart.guestToken);
      // An empty answer is ambiguous (the last line went, or an older server sent no
      // cart): only a non-empty answer without the removed line is used as is.
      final refreshFailure = await _storeChangeAnswer(
        resolvedDeliveryType,
        cart,
        looksComplete: (c) =>
            c.items.isNotEmpty && c.items.every((item) => item.id != itemId),
      );
      if (isClosed) return;
      if (refreshFailure != null && refreshFailure != 'closed') {
        emit(CartError(refreshFailure));
        return;
      }

      final mergedCart = _lastKnownCart ?? Cart.empty();
      emit(CartOperationSuccess(mergedCart, 'Item removed'));
      emit(CartLoaded(mergedCart));
    });
  }

  Future<void> clearAllItems({String? deliveryType}) async {
    if (isClosed) return;
    emit(const ClearingCart());

    final resolvedDeliveryType =
        _normalizeDeliveryType(deliveryType ?? _activeDeliveryType);
    _activeDeliveryType = resolvedDeliveryType;

    final result = await clearCart(
      ClearCartParams(
        guestToken: _guestToken,
        deliveryType: resolvedDeliveryType,
      ),
    );

    if (isClosed) return;

    result.fold((failure) => emit(CartError(failure.message)), (_) {
      _cartsByDeliveryType[resolvedDeliveryType] = Cart.empty();
      _clearCartCache(deliveryType: resolvedDeliveryType);
      _refreshMergedCart();

      final mergedCart = _lastKnownCart ?? Cart.empty();
      emit(CartOperationSuccess(mergedCart, 'Cart cleared'));
      emit(CartLoaded(mergedCart));
    });
  }
}
