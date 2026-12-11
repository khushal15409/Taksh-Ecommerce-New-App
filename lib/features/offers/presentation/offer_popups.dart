import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/my_coupons_page.dart';
import 'package:taksh_e_commerce/features/offers/data/offer_popup_api.dart';
import 'package:taksh_e_commerce/features/offers/presentation/offer_popup_dialog.dart';
import 'package:taksh_e_commerce/features/referral/presentation/refer_earn_page.dart';
import 'package:taksh_e_commerce/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:taksh_e_commerce/features/wallet/presentation/pages/wallet_page.dart';

/// Shows the admin's offer popup (admin > Offers & Popups) once per app start, at most
/// one popup, respecting its "once / daily / always" setting. Never throws: no offer,
/// no network or a screen already covered simply shows nothing.
class OfferPopups {
  OfferPopups._();

  static const String _prefsKey = 'offer_popups_seen';

  static bool _shownThisLaunch = false;
  static bool _busy = false;

  static Future<void> maybeShow(BuildContext context) async {
    if (_shownThisLaunch || _busy) return;
    _busy = true;
    try {
      final offers = await OfferPopupApi().fetch();
      if (offers.isEmpty || !context.mounted) return;

      final prefs = getIt<SharedPreferences>();
      final seen = _readSeen(prefs);
      final today = _day(DateTime.now());

      OfferPopupData? next;
      for (final offer in offers) {
        final last = seen[offer.version];
        final due = switch (offer.frequency) {
          'once' => last == null,
          'always' => true,
          _ => last != today,
        };
        if (due) {
          next = offer;
          break;
        }
      }
      if (next == null || !context.mounted) return;

      // Another dialog / page is on top (e.g. the rating sheet): try again next start.
      if (ModalRoute.of(context)?.isCurrent == false) return;

      _shownThisLaunch = true;
      // Remember only the offers that are still live, so the list never grows.
      final live = offers.map((o) => o.version).toSet();
      seen.removeWhere((key, _) => !live.contains(key));
      seen[next.version] = today;
      await prefs.setString(_prefsKey, jsonEncode(seen));

      if (!context.mounted) return;
      await OfferPopupDialog.show(
        context,
        next,
        onAction: (action) => _open(context, action),
      );
    } catch (_) {
      // A popup is a nicety: never let it break the screen it was opened from.
    } finally {
      _busy = false;
    }
  }

  static void _open(BuildContext context, String action) {
    if (!context.mounted) return;
    try {
      final loggedIn = context.read<AuthBloc>().state is Authenticated;
      switch (action) {
        case 'cart':
          context.go(AppRoutes.cart);
          break;
        case 'refer':
        case 'coupons':
        case 'wallet':
          if (!loggedIn) {
            context.push(AppRoutes.login);
            return;
          }
          final Widget page = switch (action) {
            'refer' => const ReferEarnPage(),
            'coupons' => const MyCouponsPage(),
            _ => BlocProvider(
                create: (_) => getIt<WalletCubit>()..loadWallet(),
                child: const WalletPage(),
              ),
          };
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
          break;
        case 'shop':
          context.go(AppRoutes.home);
          break;
        default:
          break;
      }
    } catch (_) {
      // Navigation is best effort.
    }
  }

  static Map<String, String> _readSeen(SharedPreferences prefs) {
    try {
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return decoded.map((k, v) => MapEntry('$k', '$v'));
    } catch (_) {
      return {};
    }
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
