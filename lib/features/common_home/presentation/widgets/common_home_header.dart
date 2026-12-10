import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/core/image_search/image_search.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/utils/cart_item_count.dart';
import 'package:taksh_e_commerce/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Logo | "Deliver to <place>" | bell | cart, then the search bar.
class CommonHomeHeader extends StatelessWidget {
  /// "Ahmedabad - 380015"; null when no location is chosen yet.
  final String? locationLabel;
  final VoidCallback onLocationTap;
  final VoidCallback onSearchTap;

  /// Paint the theme wash under the status bar too (the page then leaves the
  /// top inset to the header instead of wrapping it in a top SafeArea).
  final bool extendUnderStatusBar;

  const CommonHomeHeader({
    super.key,
    required this.locationLabel,
    required this.onLocationTap,
    required this.onSearchTap,
    this.extendUnderStatusBar = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Sizes follow the screen width, in the design's proportions: the logo is
    // about a fifth of the width, each icon button about a twelfth.
    final width = MediaQuery.sizeOf(context).width;
    final logoWidth = (width * 0.22).clamp(72.0, 120.0);
    final iconBox = (width * 0.105).clamp(36.0, 46.0);
    final brand = HomeDesign.brandGreen;
    final topInset = extendUnderStatusBar ? MediaQuery.paddingOf(context).top : 0.0;
    return Container(
      // A light wash of the App Theme's colour (fading to near white), so the
      // header follows the theme the admin picks.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(brand, Colors.white, 0.78)!,
            HomeDesign.brandGreenSoft,
            Color.lerp(HomeDesign.brandGreenSoft, Colors.white, 0.55)!,
          ],
          stops: const [0, 0.55, 1],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: brand.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(HomeDesign.pagePadding, 8 + topInset, HomeDesign.pagePadding, 12),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                HomeDesign.logoAsset,
                width: logoWidth,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Text('taksh', style: HomeDesign.heroTitle),
              ),
              Container(
                width: 1.2,
                height: iconBox * 0.7,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: Color.lerp(brand, Colors.white, 0.7),
              ),
              Expanded(
                child: InkWell(
                  onTap: onLocationTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.location_on_rounded, color: HomeDesign.brandGreen, size: 24),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.homeDeliverTo, style: HomeDesign.headerSmall.copyWith(fontSize: 11)),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      locationLabel ?? l10n.homeSelectLocation,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: HomeDesign.headerStrong.copyWith(fontSize: 14),
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: HomeDesign.ink),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              NotificationBellButton(size: iconBox),
              const SizedBox(width: 8),
              _CartButton(size: iconBox),
            ],
          ),
          const SizedBox(height: 10),
          HomeSearchBar(onTap: onSearchTap),
        ],
      ),
    );
  }
}

/// Rounded square icon button of the header.
class _HeaderIconBox extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Widget? badge;
  final String semanticLabel;
  final double size;

  const _HeaderIconBox({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.badge,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.33),
            border: Border.all(color: HomeDesign.line),
            boxShadow: HomeDesign.cardShadow,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, color: HomeDesign.ink, size: size * 0.54),
              if (badge != null) Positioned(top: -5, right: -5, child: badge!),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _CountBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 21),
      height: 21,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Text(count > 99 ? '99+' : '$count', style: HomeDesign.badge),
    );
  }
}

/// Bell with the unread count; loads the count on sign in, clears it on sign out.
class NotificationBellButton extends StatefulWidget {
  final double size;

  const NotificationBellButton({super.key, this.size = 44});

  @override
  State<NotificationBellButton> createState() => _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<NotificationBellButton> {
  final NotificationsCubit _notifications = getIt<NotificationsCubit>();

  @override
  void initState() {
    super.initState();
    if (context.read<AuthBloc>().state is Authenticated) _notifications.refreshBadge();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, current) => current is Authenticated || current is Unauthenticated,
      listener: (context, state) =>
          state is Authenticated ? _notifications.refreshBadge() : _notifications.clear(),
      child: BlocBuilder<NotificationsCubit, NotificationsState>(
        bloc: _notifications,
        buildWhen: (a, b) => a.unreadCount != b.unreadCount,
        builder: (context, state) => _HeaderIconBox(
          icon: Icons.notifications_none_outlined,
          semanticLabel: 'Notifications',
          size: widget.size,
          onTap: () => context.push(AppRoutes.notifications),
          badge: state.unreadCount > 0
              ? Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: HomeDesign.discountRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  final double size;

  const _CartButton({required this.size});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (a, b) => cartItemCountOf(a) != cartItemCountOf(b),
      builder: (context, state) {
        final count = cartItemCountOf(state);
        return _HeaderIconBox(
          icon: Icons.shopping_cart_outlined,
          semanticLabel: 'Cart',
          size: size,
          onTap: () => context.go(AppRoutes.cart),
          badge: count > 0 ? _CountBadge(count: count, color: HomeDesign.orange) : null,
        );
      },
    );
  }
}

/// White pill with a green border, search icon, hint and mic. Opens search;
/// the mic opens search with what the customer said.
class HomeSearchBar extends StatelessWidget {
  final VoidCallback onTap;

  /// Spoken text. Defaults to opening the search screen with it.
  final ValueChanged<String>? onVoiceResult;

  const HomeSearchBar({super.key, required this.onTap, this.onVoiceResult});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.homeSearchHintCommon,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.only(left: 14, right: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            border: Border.all(color: HomeDesign.searchBorder, width: 1.6),
            boxShadow: HomeDesign.softShadow,
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: HomeDesign.brandGreenDark, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.homeSearchHintCommon,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeDesign.searchHint,
                ),
              ),
              VoiceSearchButton(
                iconSize: 24,
                onResult: onVoiceResult ??
                    (text) => context.push('${AppRoutes.search}?q=${Uri.encodeQueryComponent(text)}'),
              ),
              // Photo search: opens the search screen with the picked photo.
              const ImageSearchButton(iconSize: 24),
            ],
          ),
        ),
      ),
    );
  }
}
