import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';

/// Shared links that open straight in the app.
///
/// A product / shop shared from the app is a web link, `https://<server>/p/12` or
/// `https://<server>/s/5` (see ApiConstants.productShareUrl / shopShareUrl). When the app is
/// installed Android hands that link to the app (App Link, or `takshapp://open/p/12` from the
/// share page's "Open in app" button), and Flutter gives the router its path: `/p/12`.
///
/// The app must still start the normal way (splash: login state, location, home data), so:
/// - app not started yet: the link is kept and the splash runs; when the home screen
///   ([MainShell]) appears it opens the product on top of home.
/// - app already open: home is shown and the product opened on top of it, so Back
///   returns to home instead of leaving the app.
/// Any other path is left alone, so nothing else in the router changes.
class DeepLinks {
  DeepLinks._();

  static final RegExp _product = RegExp(r'^/p/(\d+)/?$');
  static final RegExp _shop = RegExp(r'^/s/(\d+)/?$');

  static GoRouter? _router;
  static String? _pending;

  /// True once the home screen has been shown (the app finished starting).
  static bool _appReady = false;

  static void attach(GoRouter router) => _router = router;

  /// App screen for a shared link path (`/p/12` -> product 12, `/s/5` -> shop 5),
  /// or null when [uri] is not a shared link.
  static String? appRouteFor(Uri uri) {
    final path = uri.path;
    final p = _product.firstMatch(path);
    if (p != null) {
      final id = int.tryParse(p.group(1)!) ?? 0;
      return id > 0 ? AppRoutes.productDetails(id) : AppRoutes.home;
    }
    final s = _shop.firstMatch(path);
    if (s != null) {
      final id = int.tryParse(s.group(1)!) ?? 0;
      return id > 0 ? AppRoutes.shopDetails(id) : AppRoutes.home;
    }
    return null;
  }

  /// Router redirect for a shared link: where to go now, or null when [uri] is not one.
  static String? redirect(Uri uri) {
    final target = appRouteFor(uri);
    if (target == null) return null;

    if (target != AppRoutes.home) _pending = target;
    if (!_appReady) {
      // Cold start: run the splash first; the link opens once home is shown.
      return AppRoutes.splash;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => openPending());
    return AppRoutes.home;
  }

  /// Called by the home screen: the app has started; open a waiting link, if any.
  static void onHomeShown() {
    _appReady = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => openPending());
  }

  /// Opens the waiting link (once) on top of the current screen.
  static void openPending() {
    final target = _pending;
    final router = _router;
    if (target == null || router == null) return;
    _pending = null;
    try {
      router.push(target);
    } catch (e) {
      debugPrint('DeepLinks: could not open $target: $e');
    }
  }
}
