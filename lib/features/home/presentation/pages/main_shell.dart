import 'package:taksh_e_commerce/core/analytics/meta_events.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/utils/cart_item_count.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/widgets/festive_confirm_dialog.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:taksh_e_commerce/features/home/presentation/bloc/dashboard_bloc.dart';
import 'package:taksh_e_commerce/features/home/presentation/bloc/express_dashboard_bloc.dart';
import 'package:taksh_e_commerce/features/product/presentation/cubit/product_cubit.dart';

import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/routing/deep_links.dart';
import 'package:taksh_e_commerce/features/referral/data/referral_api.dart' show PendingReferral;
import 'package:taksh_e_commerce/features/offers/presentation/offer_popups.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/pages/services_page.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/bottom_nav_bar.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/reviews/presentation/review_prompt.dart';
import 'package:taksh_e_commerce/features/profile/presentation/widgets/profile_completion_nudge.dart';

/// Main shell widget with bottom navigation bar
/// Provides a consistent navigation structure across the main app screens
class MainShell extends StatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  int _currentIndex = 0;

  late final CartCubit _cartCubit;
  late final WishlistCubit _wishlistCubit;

  /// Navigation items configuration
  static final List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.home_rounded,
      activeIcon: Icons.home_rounded,
      labelKey: (context) => AppLocalizations.of(context)!.homeTab,
      route: AppRoutes.home,
    ),
    _NavItem(
      icon: Icons.category_rounded,
      activeIcon: Icons.category_rounded,
      labelKey: (context) => AppLocalizations.of(context)!.categoriesTab,
      route: AppRoutes.categories,
    ),
    // Cart is not in the bottom menu any more (cart icon in the home header).
    // _NavItem(
    //   icon: Icons.shopping_cart_rounded,
    //   activeIcon: Icons.shopping_cart_rounded,
    //   labelKey: (context) => AppLocalizations.of(context)!.cartTab,
    //   route: AppRoutes.cart,
    // ),
    _NavItem(
      icon: Icons.receipt_long_rounded,
      activeIcon: Icons.receipt_long_rounded,
      labelKey: (context) => AppLocalizations.of(context)!.ordersTab,
      route: AppRoutes.orders,
    ),
    _NavItem(
      icon: Icons.storefront_rounded,
      activeIcon: Icons.storefront_rounded,
      labelKey: (context) => AppLocalizations.of(context)!.homeShopTitle,
      route: AppRoutes.shops,
    ),
    _NavItem(
      icon: Icons.home_repair_service_rounded,
      activeIcon: Icons.home_repair_service_rounded,
      labelKey: (context) => AppLocalizations.of(context)!.homeServicesTitle,
      route: ServicesPage.route,
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      labelKey: (context) => AppLocalizations.of(context)!.profileTab,
      route: AppRoutes.profile,
    ),
  ];

  /// Position of the Profile tab in [_navItems].
  static final int _profileTabIndex =
      _navItems.indexWhere((item) => item.route == AppRoutes.profile);

  @override
  void initState() {
    super.initState();
    // The app has started: open a shared product / shop link that is waiting, if any.
    DeepLinks.onHomeShown();
    // Result of a referral code typed on the login screen (shown once).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PendingReferral.showResultIfAny(context);
    });
    // Offer popup set by admin (Offers & Popups), once per app start at most.
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) OfferPopups.maybeShow(context);
    });
    // Meta app events: wakes only if admin > Meta SDK is on for this build's App ID.
    MetaEvents.instance.start();
    _cartCubit = getIt<CartCubit>();
    _wishlistCubit = getIt<WishlistCubit>();
    _cartCubit.fetchAllCarts();
    _wishlistCubit.fetchWishlist();
    WidgetsBinding.instance.addObserver(this);
    _scheduleRatingPrompt();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleRatingPrompt();
      MetaEvents.instance.start(); // a no-op once started
    }
  }

  /// A product that was just delivered: ask for its rating from any tab.
  void _scheduleRatingPrompt() {
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (context.read<AuthBloc>().state is! Authenticated) return;
      ReviewPrompt.maybeShow(context);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCurrentIndex();
  }

  /// Update the current index based on the current route
  void _updateCurrentIndex() {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _navItems.indexWhere(
      (item) => location == item.route || location.startsWith('${item.route}/'),
    );
    // Cart (not a tab): no tab is lit.
    if (index == -1 && location == AppRoutes.cart && _currentIndex != -1) {
      setState(() => _currentIndex = -1);
      return;
    }
    if (index != -1 && index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  /// Total items in the cart for the badge (shared with the home header).
  int _extractCartItemCount(CartState state) => cartItemCountOf(state);

  /// Handle navigation item tap
  void _onItemTapped(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
      context.go(_navItems[index].route);
    }
  }

  Future<bool> _handleBack() async {
    final router = GoRouter.of(context);

    if (router.canPop()) {
      return true;
    }

    if (_currentIndex != 0) {
      _onItemTapped(0);
      return false;
    }

    final l10n = AppLocalizations.of(context)!;
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => FestiveConfirmDialog(
        title: l10n.exitAppTitle,
        message: l10n.exitAppContent,
        note: l10n.exitAppSavedNote,
        cancelLabel: l10n.cancel,
        confirmLabel: l10n.exit,
      ),
    );

    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    // Note: No BlocListener redirect to login on Unauthenticated.
    // Guest users browse freely; individual pages use GuestAuthWall
    // to guard authenticated-only content.
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardBloc>(
          create: (context) => getIt<DashboardBloc>(),
        ),
        BlocProvider<ExpressDashboardBloc>(
          create: (context) => getIt<ExpressDashboardBloc>(),
        ),
        BlocProvider<ProductCubit>(create: (context) => getIt<ProductCubit>()),
        // Cart/Wishlist are app-wide lazy singletons from GetIt.
        // Use `.value` so BlocProvider does not auto-close shared instances.
        BlocProvider<CartCubit>.value(value: _cartCubit),
        BlocProvider<WishlistCubit>.value(value: _wishlistCubit),
      ],
      child: WillPopScope(
        onWillPop: _handleBack,
        child: BlocListener<CartCubit, CartState>(
          // Tell the user when an add-to-cart attempt failed instead of
          // leaving the tap looking like it did nothing.
          listenWhen: (previous, current) =>
              previous is AddingToCart && current is CartError,
          listener: (context, state) {
            if (state is CartError) {
              AppErrorToast.show(context, message: state.message);
            }
          },
          child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              // Once a day: "Complete your profile" tip pointing at the Profile tab.
              ProfileCompletionNudge(
                onProfileTab: _currentIndex == _profileTabIndex,
                tabCount: _navItems.length,
                profileTabIndex: _profileTabIndex,
                onOpen: () => _onItemTapped(_profileTabIndex),
              ),
            ],
          ),
          bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
            buildWhen: (previous, current) =>
                _extractCartItemCount(previous) !=
                _extractCartItemCount(current),
            builder: (context, state) {
              return CustomBottomNavBar(
                currentIndex: _currentIndex,
                onTap: _onItemTapped,
                cartItemCount: _extractCartItemCount(state),
              );
            },
          ),
        ),
        ),
      ),
    );
  }
}

/// Navigation item configuration class
class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String Function(BuildContext) labelKey;
  final String route;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.labelKey,
    required this.route,
  });
}
