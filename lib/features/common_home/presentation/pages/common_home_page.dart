import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/festival/festival_widgets.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/logger/logger.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_event.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/address/presentation/utils/guest_location_picker.dart';
import 'package:taksh_e_commerce/features/address/presentation/widgets/address_selection_bottom_sheet.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/bloc/home_bloc.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/home_mode_cubit.dart';
// import 'package:taksh_e_commerce/features/common_home/presentation/pages/services_page.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_home_header.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_home_sections.dart';
// import 'package:taksh_e_commerce/features/common_home/presentation/widgets/hero_tiles.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_states.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_state.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// The common home: one dashboard for Quick and Standard. Every product is the
/// version the server picked for the customer's location; nothing here
/// decides Quick or Standard.
class CommonHomePage extends StatelessWidget {
  const CommonHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeBloc>(),
      child: const _CommonHomeView(),
    );
  }
}

class _CommonHomeView extends StatefulWidget {
  const _CommonHomeView();

  @override
  State<_CommonHomeView> createState() => _CommonHomeViewState();
}

class _CommonHomeViewState extends State<_CommonHomeView> {
  final _log = loggerWithContext({'feature': 'common_home', 'page': 'CommonHomePage'});

  /// Location key of the last request; a reload happens only when it changes.
  String? _requestedKey;

  /// Server errors in a row; the second one falls back to the old home.
  int _serverErrors = 0;

  @override
  void initState() {
    super.initState();
    _ensureAddressesLoaded();
    GuestLocation.instance.addListener(_sync);
    GuestLocation.instance.ensureLoaded();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    GuestLocation.instance.removeListener(_sync);
    super.dispose();
  }

  void _ensureAddressesLoaded() {
    if (context.read<AuthBloc>().state is! Authenticated) return;
    final state = context.read<AddressBloc>().state;
    if (state is AddressInitial || state is AddressError) {
      context.read<AddressBloc>().add(const LoadAddressesEvent());
    }
  }

  /// Ask the server again when the customer's location changed.
  void _sync({bool force = false}) {
    if (!mounted) return;
    final snapshot = readCatalogLocation(context);
    if (snapshot.pending) return; // addresses still loading
    final key = snapshot.location.key;
    if (!force && key == _requestedKey) return;
    _requestedKey = key;
    _log.infoWithContext('Location for the home', {'has_location': snapshot.hasLocation});
    context.read<HomeBloc>().add(HomeLoadRequested(snapshot.location));
  }

  Future<void> _chooseLocation() async {
    if (context.read<AuthBloc>().state is! Authenticated) {
      await pickGuestLocation(context); // listener reloads
      return;
    }
    final current = readCatalogLocation(context).selectedAddress;
    final picked = await AddressSelectionBottomSheet.show(context, currentAddress: current);
    if (picked != null && mounted) {
      context.read<AddressBloc>().add(SelectAddressForDeliveryEvent(picked));
    }
  }

  Future<void> _refresh() async {
    final bloc = context.read<HomeBloc>();
    if (bloc.state is HomeLoaded) {
      bloc.add(const HomeRefreshRequested());
    } else {
      _sync(force: true);
    }
    try {
      await bloc.stream
          .firstWhere((s) => (s is HomeLoaded && !s.refreshing) || s is HomeError)
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      // Timed out: stop the spinner.
    }
  }

  void _onHomeState(BuildContext context, HomeState state) {
    if (state is HomeLoaded) {
      _serverErrors = 0;
      return;
    }
    if (state is! HomeError || state.isNetwork) return;
    _serverErrors++;
    if (_serverErrors == 1) {
      // One quiet retry for a passing server hiccup.
      Future<void>.delayed(const Duration(seconds: 1), () => _sync(force: true));
    } else {
      // The common home keeps failing: show the old home rather than an error.
      getIt<HomeModeCubit>().fallBackToLegacy(state.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (_, s) => s is Authenticated || s is Unauthenticated,
          listener: (_, __) {
            _ensureAddressesLoaded();
            _sync();
          },
        ),
        BlocListener<AddressBloc, AddressState>(listener: (_, __) => _sync()),
        // The device location can arrive after the home opened.
        BlocListener<SplashCubit, SplashState>(listener: (_, __) => _sync()),
        BlocListener<HomeBloc, HomeState>(listener: _onHomeState),
      ],
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, HomeDesign.page),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Festival wash / animation behind the home (nothing without a festival).
            const Positioned.fill(child: FestivalHomeBackdrop()),
            SafeArea(
          // The header paints its theme wash under the status bar itself.
          top: false,
          bottom: false,
          child: Column(
            children: [
              BlocBuilder<AddressBloc, AddressState>(
                builder: (context, _) => ListenableBuilder(
                  listenable: GuestLocation.instance,
                  builder: (context, _) => CommonHomeHeader(
                    locationLabel: catalogLocationLabel(readCatalogLocation(context)),
                    onLocationTap: _chooseLocation,
                    onSearchTap: () => context.push(AppRoutes.search),
                    extendUnderStatusBar: true,
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: HomeDesign.brandGreen,
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    slivers: [
                      // The admin's festival greeting (takes no space without one).
                      const SliverToBoxAdapter(child: FestivalHomeBanner()),
                      // TEMPORARILY HIDDEN: the Services / Shop tiles. Services and Shops are
                      // tabs of the bottom menu now. Uncomment (and the two imports) to bring them back.
                      // SliverToBoxAdapter(
                      //   child: Padding(
                      //     padding: const EdgeInsets.only(top: 4, bottom: 16),
                      //     child: HeroTiles(
                      //       onServices: () => context.push(ServicesPage.route),
                      //       onShop: () => context.push(AppRoutes.shops),
                      //     ),
                      //   ),
                      // ),
                      const SliverToBoxAdapter(child: SizedBox(height: 8)),
                      SliverToBoxAdapter(child: _content()),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        switch (state) {
          case HomeInitial():
          case HomeLoading():
            return const HomeSkeleton();
          case HomeError():
            return HomeErrorView(
              offline: state.isNetwork,
              message: state.message,
              onRetry: () => _sync(force: true),
            );
          case HomeLoaded():
            final hasLocation = state.location.hasCoordinates || (state.location.pincode?.isNotEmpty ?? false);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // One dashboard: no Quick / Standard strip, only the location prompt when needed.
                if (!hasLocation) LocationPromptCard(onSetLocation: _chooseLocation),
                if (state.dashboard.isEmpty)
                  HomeMessageView(
                    icon: Icons.storefront_outlined,
                    title: l10n.homeEmptyTitle,
                    body: l10n.homeEmptyBody,
                    actionLabel: l10n.homeSetLocationAction,
                    onAction: _chooseLocation,
                  )
                else
                  CommonHomeSections(dashboard: state.dashboard, location: state.location),
              ],
            );
        }
      },
    );
  }
}
