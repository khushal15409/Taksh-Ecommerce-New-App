import 'dart:async';
import 'dart:io' show Platform;

import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';

/// Meta (Facebook) app events, controlled from admin > Meta SDK.
///
/// Safe by design:
///  - The SDK stays asleep (no network, nothing logged) unless admin switched
///    app events on AND the App ID saved in admin equals the App ID this build
///    was made with (see docs/meta-sdk.md). A build without a Meta App ID never
///    wakes it.
///  - Android only for now; on other platforms every call does nothing.
///  - Every call returns at once and never throws: an analytics problem can
///    never break a screen, the cart or checkout.
class MetaEvents {
  MetaEvents._();

  static final MetaEvents instance = MetaEvents._();

  static const String _currency = 'INR';
  static const String _registeredKey = 'meta_registration_logged';

  FacebookAppEvents? _fb;
  Map<String, bool> _events = const {};
  Future<void>? _starting;
  int? _pendingRegistrationUserId;
  final Set<String> _purchasesLogged = {};

  bool get _ready => _fb != null;

  /// Reads the admin settings and wakes the SDK when allowed. Safe to call
  /// many times; a failed attempt is tried again on the next call.
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    try {
      if (kIsWeb || !Platform.isAndroid || _ready) return;

      final res = await getIt<ApiClient>().get(ApiConstants.metaConfig);
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map || data['enabled'] != true) return;

      final appId = '${data['app_id'] ?? ''}'.trim();
      if (appId.isEmpty) return;

      final fb = FacebookAppEvents();
      final builtWith = (await fb.getApplicationId())?.trim() ?? '';
      if (builtWith != appId) {
        debugPrint('MetaEvents: app built with another Meta App ID, SDK stays off');
        return;
      }

      await fb.initializeSdk();
      await fb.setAdvertiserIdCollectionEnabled(data['advertiser_id'] == true);

      final events = data['events'];
      _events = {
        if (events is Map)
          for (final e in events.entries) '${e.key}': e.value == true,
      };
      _fb = fb;

      if (_on('app_open')) await fb.activateApp();

      final pending = _pendingRegistrationUserId;
      _pendingRegistrationUserId = null;
      if (pending != null) completedRegistration(pending);
    } catch (e) {
      debugPrint('MetaEvents: not started ($e)');
    } finally {
      // Not started (offline, server error, ...): allow another try later.
      if (!_ready) _starting = null;
    }
  }

  bool _on(String event) => _events[event] == true;

  /// Runs [call] when the SDK is awake and [event] is switched on. Never throws.
  void _log(String event, Future<void> Function(FacebookAppEvents fb) call) {
    final fb = _fb;
    if (fb == null || !_on(event)) return;
    try {
      unawaited(call(fb).catchError((Object e) {
        debugPrint('MetaEvents: $event not logged ($e)');
      }));
    } catch (e) {
      debugPrint('MetaEvents: $event not logged ($e)');
    }
  }

  /// A new account finished its first login (logged once per account).
  void completedRegistration(int userId) {
    if (!_ready) {
      // Admin settings not loaded yet: send it once they are.
      _pendingRegistrationUserId = userId;
      return;
    }
    if (!_on('registration')) return;
    unawaited(() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final done = prefs.getStringList(_registeredKey) ?? const <String>[];
        if (done.contains('$userId')) return;
        await prefs.setStringList(_registeredKey, [...done, '$userId']);
        _log('registration', (fb) => fb.logCompletedRegistration(registrationMethod: 'phone_otp'));
      } catch (_) {}
    }());
  }

  void viewContent({required int productId, String? name, double? price}) {
    _log('view_content', (fb) => fb.logViewContent(
          id: '$productId',
          type: 'product',
          currency: _currency,
          price: price,
          content: {if (name != null) 'name': name},
        ));
  }

  void addToCart({required String id, required double price, int qty = 1}) {
    _log('add_to_cart', (fb) => fb.logAddToCart(
          id: id,
          type: 'product',
          currency: _currency,
          price: price,
          content: {'quantity': qty},
        ));
  }

  void addToWishlist({required int productId}) {
    _log('add_to_wishlist', (fb) => fb.logAddToWishlist(
          id: '$productId',
          type: 'product',
          currency: _currency,
          price: 0,
        ));
  }

  void search(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _log('search', (fb) => fb.logEvent(
          name: FacebookAppEvents.eventNameSearched,
          parameters: {
            FacebookAppEvents.paramNameSearchString: q,
            FacebookAppEvents.paramNameContentType: 'product',
          },
        ));
  }

  void initiateCheckout({double? total, int? numItems}) {
    _log('initiate_checkout', (fb) => fb.logInitiatedCheckout(
          totalPrice: total,
          currency: _currency,
          contentType: 'product',
          numItems: numItems,
        ));
  }

  /// An order was placed (cash) or paid (online). Logged once per order key.
  /// Off when admin sends Purchase from the server (Conversions API).
  void purchase({required String orderKey, required double amount, int? numItems}) {
    if (!_ready || !_on('purchase') || !_purchasesLogged.add(orderKey)) return;
    _log('purchase', (fb) => fb.logPurchase(
          amount: amount,
          currency: _currency,
          parameters: {
            FacebookAppEvents.paramNameOrderId: orderKey,
            if (numItems != null) FacebookAppEvents.paramNameNumItems: numItems,
          },
        ));
  }
}
