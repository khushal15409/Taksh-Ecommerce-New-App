import 'package:taksh_e_commerce/core/analytics/meta_events.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/features/go_live/presentation/go_live_guard.dart';
import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/features/cart/presentation/utils/guest_cart_guard.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/features/address/presentation/utils/guest_location_picker.dart';
import 'package:taksh_e_commerce/core/utils/delivery_estimate.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/core/utils/quick_availability.dart';
import 'package:taksh_e_commerce/core/utils/quick_location.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_event.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/address/presentation/widgets/address_selection_bottom_sheet.dart';
import 'package:taksh_e_commerce/features/quick_delivery/presentation/cubit/quick_product_availability_cubit.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/widgets/add_to_cart_button.dart';
import 'package:taksh_e_commerce/features/cart/presentation/services/variant_cache_service.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/selected_checkout_items.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product_image.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product_variant.dart';
import 'package:taksh_e_commerce/features/product/presentation/cubit/delivery_check_cubit.dart';
import 'package:taksh_e_commerce/features/product/presentation/cubit/delivery_check_state.dart';
import 'package:taksh_e_commerce/features/product/presentation/cubit/product_cubit.dart';
import 'package:taksh_e_commerce/features/product/presentation/cubit/product_state.dart';
import 'package:taksh_e_commerce/features/product/presentation/cubit/similar_products_cubit.dart';
import 'package:taksh_e_commerce/features/product/presentation/widgets/similar_products_section.dart';
import 'package:taksh_e_commerce/features/reviews/presentation/widgets/product_rate_action.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/cubit/wishlist_state.dart';

/// Product details page for ecommerce products
class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  /// Selected variant for add to cart
  ProductVariant? _selectedVariant;

  bool _isBuyNowLoading = false;

  /// Cubit for managing similar products
  late final SimilarProductsCubit _similarProductsCubit;

  /// Cubit for checking delivery availability
  late final DeliveryCheckCubit _deliveryCheckCubit;

  /// Quick only: the server's verdict for the selected address. Add to Cart and
  /// Buy Now stay disabled until it says `available` for the current variant.
  late final QuickProductAvailabilityCubit _availabilityCubit;

  /// Last key handed to the cubit, so a rebuild can never re-request in a loop.
  String? _lastAvailabilityKey;

  final TextEditingController _pincodeController = TextEditingController();

  final PageController _imagePageController = PageController();
  int _imageIndex = 0;
  bool _descriptionExpanded = false;

  static Color get _accent => HomeDesign.orange;
  static Color get _greenTint => HomeDesign.brandGreenSoft;

  @override
  void initState() {
    super.initState();
    _similarProductsCubit = getIt<SimilarProductsCubit>();
    _deliveryCheckCubit = getIt<DeliveryCheckCubit>();
    _availabilityCubit = getIt<QuickProductAvailabilityCubit>();
    GuestLocation.instance.addListener(_onGuestLocationChanged);
    GuestLocation.instance.ensureLoaded();
  }

  /// A visitor who is not signed in picked another place: ask the server again.
  void _onGuestLocationChanged() {
    if (!mounted) return;
    final productState = context.read<ProductCubit>().state;
    if (productState is ProductDetailsLoaded) {
      _syncAvailability(productState.product);
    }
  }

  @override
  void dispose() {
    GuestLocation.instance.removeListener(_onGuestLocationChanged);
    _pincodeController.dispose();
    _imagePageController.dispose();
    _similarProductsCubit.close();
    _deliveryCheckCubit.close();
    _availabilityCubit.close();
    super.dispose();
  }

  /// Light page behind the white section cards.
  static const Color _pageTint = Color(0xFFF4F7F4);

  /// App bar buttons: the dashboard header's icon boxes.
  static final ButtonStyle _appBarButtonStyle = IconButton.styleFrom(
    backgroundColor: Colors.white,
    elevation: 0,
    padding: EdgeInsets.zero,
    iconSize: 20,
    minimumSize: const Size(40, 40),
    fixedSize: const Size(40, 40),
    side: const BorderSide(color: HomeDesign.line),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
  );

  /// Opens the phone's share sheet (WhatsApp, Telegram, SMS, ...) with the
  /// product's name and its public link (`<server>/p/<id>`), which opens in
  /// any browser with a preview of the product.
  Future<void> _shareProduct(BuildContext buttonContext, int productId, String name) async {
    final l10n = AppLocalizations.of(context)!;
    // iPad shows the share sheet as a popover next to the button.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      await Share.share(
        l10n.productShareText(name, ApiConstants.productShareUrl(productId)),
        subject: name,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (mounted) AppToast.error(context, l10n.somethingWentWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SimilarProductsCubit>.value(
      value: _similarProductsCubit,
      child: BlocProvider<DeliveryCheckCubit>.value(
        value: _deliveryCheckCubit,
        child: BlocProvider<QuickProductAvailabilityCubit>.value(
          value: _availabilityCubit,
          child: BlocListener<AddressBloc, AddressState>(
          // A different selected address means a different verdict.
          listenWhen: (previous, current) =>
              _selectedAddressOf(previous)?.id !=
              _selectedAddressOf(current)?.id,
          listener: (context, _) {
            // The pincode box is never filled in for the customer: the
            // verdict shown is always for a pincode they typed and checked.
            final productState = context.read<ProductCubit>().state;
            if (productState is ProductDetailsLoaded) {
              _syncAvailability(productState.product);
            }
          },
          child: Scaffold(
          backgroundColor: AppBackground.scaffold(context, _pageTint),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            leadingWidth: 56,
            title: Text(
              AppLocalizations.of(context)!.productDetails,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeDesign.headerStrong.copyWith(fontSize: 17),
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: _appBarButtonStyle,
                color: HomeDesign.ink,
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
              ),
            ),
            actions: [
              // Share the product link (enabled once the product has loaded).
              BlocBuilder<ProductCubit, ProductState>(
                builder: (context, productState) {
                  final product = productState is ProductDetailsLoaded ? productState.product : null;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Builder(
                      builder: (buttonContext) => IconButton(
                        tooltip: AppLocalizations.of(context)!.productShare,
                        onPressed: product == null
                            ? null
                            : () => _shareProduct(buttonContext, product.id, product.name),
                        style: _appBarButtonStyle,
                        color: HomeDesign.ink,
                        icon: const Icon(Icons.share_outlined, size: 20),
                      ),
                    ),
                  );
                },
              ),
              BlocBuilder<WishlistCubit, WishlistState>(
                builder: (context, wishlistState) {
                  // Extract current product ID from ProductCubit state
                  final productState = context.watch<ProductCubit>().state;
                  int? productId;
                  if (productState is ProductDetailsLoaded) {
                    productId = productState.product.id;
                  }

                  final isWishlisted =
                      productId != null &&
                      context.read<WishlistCubit>().isWishlisted(productId);
                  final isLoading =
                      (wishlistState is AddingToWishlist &&
                          wishlistState.productId == productId) ||
                      (wishlistState is RemovingFromWishlist &&
                          wishlistState.productId == productId);

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      onPressed: productId == null || isLoading
                          ? null
                          : () {
                              context.read<WishlistCubit>().toggleWishlist(
                                productId: productId!,
                              );
                            },
                      style: _appBarButtonStyle.copyWith(
                        backgroundColor: WidgetStateProperty.all(Colors.white),
                      ),
                      icon: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              isWishlisted
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isWishlisted
                                  ? HomeDesign.discountRed
                                  : HomeDesign.ink,
                            ),
                    ),
                  );
                },
              ),
              BlocBuilder<CartCubit, CartState>(
                builder: (context, _) {
                  final cartCubit = context.read<CartCubit>();
                  final count =
                      cartCubit.quickCart.totalItems +
                      cartCubit.standardCart.totalItems;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Badge(
                      isLabelVisible: count > 0,
                      backgroundColor: HomeDesign.orange,
                      label: Text('$count'),
                      child: IconButton(
                        onPressed: () => context.go(AppRoutes.cart),
                        style: _appBarButtonStyle,
                        color: HomeDesign.ink,
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: BlocConsumer<ProductCubit, ProductState>(
            listener: (context, state) {
              // Fetch similar products when product details are loaded
              if (state is ProductDetailsLoaded) {
                MetaEvents.instance.viewContent(
                  productId: state.product.id,
                  name: state.product.name,
                  price: state.product.salePrice ?? state.product.originalPrice,
                );
                _similarProductsCubit.fetchSimilarProducts(
                  categoryId: state.product.categoryId,
                  currentProductId: state.product.id,
                  limit: 10,
                );
              }
            },
            builder: (context, state) {
              if (state is ProductDetailsLoading) {
                return Center(
                  child: CircularProgressIndicator(color: HomeDesign.brandGreen),
                );
              }

              if (state is ProductError) {
                return _buildErrorState(context, state.message);
              }

              if (state is ProductDetailsLoaded) {
                _cacheVariantLabels(state.product);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _syncAvailability(state.product);
                });
                // Auto-select first variant if available
                if (_selectedVariant == null &&
                    state.product.variants != null &&
                    state.product.variants!.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _selectedVariant =
                            _preferredVariant(state.product) ??
                            state.product.variants!.first;
                      });
                    }
                  });
                }
                // Rebuilt when the availability verdict changes, so stock badge and
                // the Add to Cart / Buy Now buttons always follow the latest verdict.
                return BlocBuilder<QuickProductAvailabilityCubit,
                    QuickProductAvailabilityState>(
                  builder: (context, _) =>
                      _buildProductContent(context, state.product),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
          ),
        ),
      ),
    );
  }

  /// Selected delivery address of an AddressBloc state (null while unknown).
  Address? _selectedAddressOf(AddressState state) {
    if (state is AddressesLoaded) return state.selectedAddress;
    if (state is AddressOperationSuccess) return state.selectedAddress;
    if (state is AddressOperationError) return state.selectedAddress;
    return null;
  }

  /// Location the Quick verdict is asked for: the same precedence the Quick
  /// dashboard uses (selected address, saved address, device). Null while the
  /// addresses are still loading.
  ({QuickLocation? location, bool ready}) _quickLocation() {
    // No saved addresses to wait for when not signed in: the place the visitor
    // picked (or the device location) is used.
    if (context.read<AuthBloc>().state is! Authenticated) {
      final splash = context.read<SplashCubit>();
      final device = splash.currentLocation;
      return (
        location: resolveQuickLocation(
          deviceLatitude: device?.latitude,
          deviceLongitude: device?.longitude,
          deviceAllowed: splash.hasLocationPermission,
        ),
        ready: true,
      );
    }
    final state = context.read<AddressBloc>().state;
    List<Address>? saved;
    Address? selected;
    if (state is AddressesLoaded) {
      saved = state.addresses;
      selected = state.selectedAddress;
    } else if (state is AddressOperationSuccess) {
      saved = state.addresses;
      selected = state.selectedAddress;
    } else if (state is AddressOperationError) {
      saved = state.addresses;
      selected = state.selectedAddress;
    } else if (state is AddressError) {
      saved = const <Address>[];
    }
    if (saved == null) return (location: null, ready: false);

    final splash = context.read<SplashCubit>();
    final device = splash.currentLocation;
    return (
      location: resolveQuickLocation(
        selected: selected,
        saved: saved,
        deviceLatitude: device?.latitude,
        deviceLongitude: device?.longitude,
        deviceAllowed: splash.hasLocationPermission,
      ),
      ready: true,
    );
  }

  /// Asks the server for this product's availability at the selected address.
  /// Standard products are never gated. Repeats for an unchanged
  /// product / variant / address are ignored here and in the cubit.
  /// Product whose Go Live answer was asked ahead (once per product and place).
  String? _goLivePrefetchKey;

  void _syncAvailability(Product product, {bool force = false}) {
    if (!mounted) return;
    final prefetchKey = '${product.id}|${DeliveryContext.instance.pincode}|${DeliveryContext.instance.serverAddressId}';
    if (_goLivePrefetchKey != prefetchKey) {
      _goLivePrefetchKey = prefetchKey;
      GoLiveGuard.prefetch(productId: product.id);
    }
    if (!product.isExpress30) {
      _lastAvailabilityKey = null;
      _availabilityCubit.reset();
      return;
    }
    final resolved = _quickLocation();
    if (!resolved.ready) return; // addresses still loading: stays not orderable

    final variantId = _selectedOrPreferredVariant(product)?.id;
    final key = QuickProductAvailabilityCubit.keyFor(
      product.id,
      variantId,
      resolved.location,
    );
    if (!force && key == _lastAvailabilityKey) return;
    _lastAvailabilityKey = key;
    _availabilityCubit.check(
      productId: product.id,
      variantId: variantId,
      location: resolved.location,
      force: force,
    );
  }

  /// A Quick product can be ordered only after the server said `available`
  /// for the current variant and address; any other state keeps it disabled.
  bool _quickOrderable(Product product) =>
      !product.isExpress30 || _availabilityCubit.state.canOrder;

  Future<void> _changeAddress(Product product) async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      // Not signed in: choose the delivery place on the map (login comes at add to cart / buy).
      await pickGuestLocation(context);
      return;
    }
    final addressBloc = context.read<AddressBloc>();
    final picked = await AddressSelectionBottomSheet.show(
      context,
      currentAddress: _selectedAddressOf(addressBloc.state),
    );
    if (picked != null && mounted) {
      // The AddressBloc listener above re-checks availability for the new address.
      addressBloc.add(SelectAddressForDeliveryEvent(picked));
    }
  }

  /// Availability panel of a Quick product at the selected address.
  Widget _buildQuickAvailabilityPanel(Product product) {
    if (!product.isExpress30) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<QuickProductAvailabilityCubit,
        QuickProductAvailabilityState>(
      builder: (context, state) {
        late final Color tone;
        late final Color background;
        late final IconData icon;
        late final String text;
        var showChangeAddress = false;
        var showRetry = false;
        var loading = false;

        if (state.phase == QuickAvailabilityPhase.failed) {
          tone = const Color(0xFFB45309);
          background = const Color(0xFFFFF4E5);
          icon = Icons.error_outline_rounded;
          text = l10n.quickAvailabilityFailed;
          showRetry = true;
        } else if (state.phase == QuickAvailabilityPhase.checked &&
            state.availability != null) {
          final availability = state.availability!;
          if (availability.canOrder) {
            tone = HomeDesign.brandGreen;
            background = _greenTint;
            icon = Icons.check_circle_rounded;
            text = l10n.quickAvailabilityAvailable;
          } else {
            tone = const Color(0xFFB71C1C);
            background = const Color(0xFFFFEBEE);
            icon = availability.status.isLocationLevel
                ? Icons.location_off_rounded
                : Icons.remove_shopping_cart_rounded;
            text = _unavailableText(availability, l10n);
            showChangeAddress = availability.status.isLocationLevel;
          }
        } else {
          // idle / checking: not orderable yet
          tone = HomeDesign.inkSoft;
          background = const Color(0xFFF5F5F5);
          icon = Icons.hourglass_empty_rounded;
          text = l10n.quickAvailabilityChecking;
          loading = true;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: tone.withOpacity(0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  loading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: tone,
                          ),
                        )
                      : Icon(icon, size: 18, color: tone),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.quickAvailabilityTitle,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: tone,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          text,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: HomeDesign.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (showChangeAddress || showRetry)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: showRetry
                        ? () => _syncAvailability(product, force: true)
                        : () => _changeAddress(product),
                    icon: Icon(
                      showRetry
                          ? Icons.refresh_rounded
                          : Icons.edit_location_alt_rounded,
                      size: 16,
                    ),
                    label: Text(
                      showRetry ? l10n.retry : l10n.changeAddress,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Customer text of an unavailable verdict. The server message is in the
  /// customer's language; the ARB text is the fallback.
  String _unavailableText(
    QuickProductAvailability availability,
    AppLocalizations l10n,
  ) {
    final fromServer = availability.message;
    if (fromServer != null) return fromServer;
    switch (availability.status) {
      case QuickAvailabilityStatus.areaUnserviceable:
        return l10n.quickAvailabilityNotInArea;
      case QuickAvailabilityStatus.outOfStock:
        return l10n.quickAvailabilityOutOfStock;
      case QuickAvailabilityStatus.locationRequired:
        return l10n.quickAvailabilityLocationRequired;
      default:
        return l10n.quickAvailabilityUnavailable;
    }
  }

  Widget _buildProductContent(BuildContext context, Product product) {
    final l10n = AppLocalizations.of(context)!;
    final hasVariants =
        product.variants != null && product.variants!.isNotEmpty;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageGallery(product),
                // Name, price and the main facts.
                _sectionCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopMetaRow(product),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.hasFoodType) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 4, right: 8),
                              child: _FoodTypeMark(
                                isVeg: product.foodType == 'veg',
                              ),
                            ),
                          ],
                          Expanded(
                            child: Text(
                              product.name,
                              style: HomeDesign.headerStrong.copyWith(
                                fontSize: 20,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedWeightLabel(product),
                        style: HomeDesign.caption.copyWith(fontSize: 13),
                      ),
                      _buildBrandSkuLine(product),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: HomeDesign.line),
                      const SizedBox(height: 12),
                      _buildPriceRow(context, product),
                      _buildReturnWindow(product),
                      if (!product.isExpress30) ...[
                        const SizedBox(height: 10),
                        const DeliveryEstimateBanner(),
                      ],
                    ],
                  ),
                ),
                _buildPromiseStrip(l10n),
                if (hasVariants) _sectionCard(_buildVariantsSection(product)),
                // Where it can be delivered.
                _sectionCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.isExpress30) ...[
                        _buildQuickAvailabilityPanel(product),
                        const SizedBox(height: 12),
                      ],
                      _buildDeliveryAvailabilitySection(
                        product.id,
                        variantId: _selectedOrPreferredVariant(product)?.id,
                        isQuick: product.isExpress30,
                      ),
                    ],
                  ),
                ),
                _sectionCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDescriptionSection(context, product),
                      ..._buildSpecificationsSection(product),
                    ],
                  ),
                ),
                if (product.ratingSummary != null)
                  _sectionCard(_buildRatingSection(context, product)),
                // Only for a signed-in customer (a guest's request would be refused); it
                // draws nothing unless this product was delivered to them.
                if (context.read<AuthBloc>().state is Authenticated)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ProductRateAction(
                      productId: product.id,
                      productName: product.name,
                      imageUrl: product.primaryImageUrl,
                    ),
                  ),
                const SizedBox(height: 18),
                SimilarProductsSection(
                  title: l10n.similarProducts,
                  cardWidth: 140,
                  cardHeight: 214,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        _buildBottomBar(product),
      ],
    );
  }

  /// A white rounded section of the page (dashboard card style).
  Widget _sectionCard(Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: HomeDesign.softShadow,
      ),
      child: child,
    );
  }

  /// "Great Offers · Reliable Delivery · Quality Products" (same promises as
  /// the dashboard's promo banner).
  Widget _buildPromiseStrip(AppLocalizations l10n) {
    Widget promise(IconData icon, String label) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: HomeDesign.brandGreen),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: HomeDesign.tileLabel.copyWith(
              fontSize: 11,
              color: HomeDesign.heroInk,
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: HomeDesign.cardRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: HomeDesign.promoBanner,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          promise(Icons.local_offer_rounded, l10n.homePromoOffers),
          promise(Icons.local_shipping_rounded, l10n.homePromoDelivery),
          promise(Icons.verified_rounded, l10n.homePromoQuality),
        ],
      ),
    );
  }

  /// "7 days return" / "No returns" under the price (hidden when the server
  /// did not send the window).
  Widget _buildReturnWindow(Product product) {
    final days = product.returnDays;
    if (days == null) return const SizedBox.shrink();
    final returnable = days > 0;
    final color = returnable ? HomeDesign.brandGreen : HomeDesign.inkSoft;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: returnable ? _greenTint : const Color(0xFFF1F3F5),
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              returnable
                  ? Icons.assignment_return_rounded
                  : Icons.block_rounded,
              size: 15,
              color: color,
            ),
            const SizedBox(width: 6),
            Text(
              returnable
                  ? (days == 1 ? '1 day return' : '$days days return')
                  : 'No returns',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "Brand: X | SKU: Y" line under the name.
  Widget _buildBrandSkuLine(Product product) {
    final brand = product.brand?.name.trim() ?? '';
    final sku = _selectedOrPreferredVariant(product)?.sku ?? '';
    if (brand.isEmpty && sku.isEmpty) return const SizedBox.shrink();
    const style = TextStyle(
      color: HomeDesign.inkSoft,
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (brand.isNotEmpty) Text('Brand: $brand', style: style),
          if (brand.isNotEmpty && sku.isNotEmpty)
            const Text('|', style: style),
          if (sku.isNotEmpty)
            Text(AppLocalizations.of(context)!.sku(sku), style: style),
        ],
      ),
    );
  }

  /// Fixed bottom bar: price summary + Add to Cart / Buy Now.
  Widget _buildBottomBar(Product product) {
    final selectedVariant = _selectedOrPreferredVariant(product);
    final variantId = selectedVariant?.id;
    final isInStock = _effectiveInStock(product);
    // Quick: in stock somewhere is not enough, this address must be able to order it.
    final quickBlocked = isInStock && !_quickOrderable(product);

    // Without a purchasable variant (and in stock) there is nothing to act on.
    if (isInStock && variantId == null) return const SizedBox.shrink();

    final salePrice = _displaySalePrice(product);
    final originalPrice = _displayOriginalPrice(product);
    final hasDiscount =
        salePrice != null &&
        originalPrice != null &&
        salePrice < originalPrice;

    final priceBlock = salePrice == null
        ? const SizedBox.shrink()
        : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 96),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '₹${_formatPrice(salePrice)}',
                        style: HomeDesign.price.copyWith(fontSize: 20),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          '₹${_formatPrice(originalPrice)}',
                          style: HomeDesign.mrp,
                        ),
                      ],
                    ],
                  ),
                  if (hasDiscount)
                    Text(
                      'You save ₹${_formatPrice(originalPrice - salePrice)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                ],
              ),
            ),
          );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: isInStock && !quickBlocked
              ? Row(
                  children: [
                    priceBlock,
                    const SizedBox(width: 10),
                    Expanded(
                      // Once this variant is in the cart, offer "View Cart"
                      // instead of "Add to Cart".
                      child: BlocBuilder<CartCubit, CartState>(
                        builder: (context, _) {
                          final cartCubit = context.read<CartCubit>();
                          final inCart =
                              (product.isExpress30
                                      ? cartCubit.quickCart
                                      : cartCubit.standardCart)
                              .items
                              .any(
                                (item) =>
                                    item.productVariantId == variantId &&
                                    CartCubit.matchesDeliveryType(
                                      item,
                                      _deliveryTypeFor(product),
                                    ),
                              );
                          if (inCart) return _buildViewCartButton();
                          return AddToCartButton(
                            productVariantId: variantId!,
                            productId: product.id,
                            size: 'large',
                            outlined: true,
                            isQuickDelivery: product.isExpress30,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _buildBuyNowButton(product)),
                  ],
                )
              : _buildOutOfStockActions(
                  product,
                  messageOverride: quickBlocked ? _quickBlockedMessage() : null,
                ),
        ),
      ),
    );
  }

  Widget _buildViewCartButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => context.go(AppRoutes.cart),
        style: OutlinedButton.styleFrom(
          foregroundColor: HomeDesign.brandGreen,
          backgroundColor: HomeDesign.brandGreenSoft,
          side: BorderSide(color: HomeDesign.brandGreen, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: const Size(0, 46),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart_checkout_rounded, size: 17),
              SizedBox(width: 6),
              Text(
                'View Cart',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBuyNowButton(Product product) {
    return ElevatedButton(
      onPressed: _isBuyNowLoading
          ? null
          : () {
              // Guest users must log in before buying.
              final authState = context.read<AuthBloc>().state;
              if (authState is! Authenticated) {
                final redirectTarget = AppRoutes.productDetails(product.id);
                context.push(
                  '${AppRoutes.login}?redirectAfter=${Uri.encodeComponent(redirectTarget)}',
                );
                return;
              }
              _handleBuyNow(product);
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: _accent.withOpacity(0.6),
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 10),
        minimumSize: const Size(0, 46),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: _isBuyNowLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.flash_on_rounded, size: 17),
                  SizedBox(width: 4),
                  Text(
                    'Buy Now',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
    );
  }

  /// Why a Quick product in stock somewhere still cannot be ordered here.
  String _quickBlockedMessage() {
    final l10n = AppLocalizations.of(context)!;
    final state = _availabilityCubit.state;
    if (state.phase == QuickAvailabilityPhase.failed) {
      return l10n.quickAvailabilityFailed;
    }
    final availability = state.availability;
    if (state.phase == QuickAvailabilityPhase.checked && availability != null) {
      return _unavailableText(availability, l10n);
    }
    return l10n.quickAvailabilityChecking;
  }

  Widget _buildOutOfStockActions(Product product, {String? messageOverride}) {
    final outOfStockMessage =
        messageOverride ?? _effectiveOutOfStockMessage(product);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBEE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEF9A9A), width: 1),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFFE53935),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  outOfStockMessage,
                  style: const TextStyle(
                    color: Color(0xFFB71C1C),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  disabledForegroundColor: const Color(0xFFBDBDBD),
                  side: const BorderSide(color: Color(0xFFBDBDBD), width: 1.6),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Add to Cart',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  disabledBackgroundColor: const Color(0xFFBDBDBD),
                  disabledForegroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Buy Now',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _handleBuyNow(Product product) async {
    // Never rely on the button being disabled: no verdict, no purchase.
    if (!_quickOrderable(product)) {
      _showOutOfStockSnackBar(_quickBlockedMessage());
      return;
    }
    if (!_effectiveInStock(product)) {
      _showOutOfStockSnackBar(
        _effectiveOutOfStockMessage(product),
      );
      return;
    }

    final variantId = _selectedOrPreferredVariant(product)?.id;
    if (variantId == null) return;

    // Browsing is open to everyone; buying needs a login.
    if (!ensureLoggedInForCart(context)) return;
    if (_isBuyNowLoading) return;

    // Go Live: the shop must deliver to the customer's pincode / address. Buy Now never
    // goes on without an `available` answer (by PRODUCT id). The button shows its
    // spinner from the tap on, so the check is not mistaken for a tap that did nothing.
    setState(() => _isBuyNowLoading = true);
    final canBuy = await GoLiveGuard.ensureCanBuy(context, productId: product.id);
    if (!mounted) return;
    if (!canBuy) {
      setState(() => _isBuyNowLoading = false);
      return;
    }

    final cartCubit = context.read<CartCubit>();
    final cart = _getCartFromState(cartCubit.state);
    final existingItem = cart?.items
        .where(
          (item) =>
              item.productVariantId == variantId &&
              CartCubit.matchesDeliveryType(
                item,
                _deliveryTypeFor(product),
              ),
        )
        .firstOrNull;

    setState(() {
      _isBuyNowLoading = true;
    });

    if (existingItem == null) {
      await cartCubit.addItemToCart(
        productVariantId: variantId,
        qty: 1,
        deliveryType: _deliveryTypeFor(product),
      );
    }

    if (!mounted) return;

    final cartState = cartCubit.state;

    setState(() {
      _isBuyNowLoading = false;
    });

    if (cartState is CartError) {
      // The server refused the line (stock or area changed since the check): ask
      // again, so the page shows the current verdict instead of a stale "available".
      if (product.isExpress30) _syncAvailability(product, force: true);
      // Server rules (delivery bucket / vendor conflicts) come with their own
      // message: show it as is, never convert the product silently.
      if (cartState.message.trim().isNotEmpty) {
        _showOutOfStockSnackBar(cartState.message);
      } else {
        _showCalmErrorToast(context);
      }
      return;
    }

    if (cartState is CartLoaded ||
        cartState is CartOperationSuccess ||
        existingItem != null) {
      final updatedCart = existingItem != null
          ? cart
          : _getCartFromState(cartState);
      if (updatedCart == null || updatedCart.items.isEmpty) {
        AppToastMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cart is empty. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Buy now should proceed with the currently selected variant only.
      final selectedItem = updatedCart.items
          .where(
            (item) =>
                item.productVariantId == variantId &&
                CartCubit.matchesDeliveryType(
                  item,
                  _deliveryTypeFor(product),
                ),
          )
          .firstOrNull;

      final checkoutItems = selectedItem != null
          ? <CartItem>[selectedItem]
          : updatedCart.items;

      final subtotal = checkoutItems.fold<double>(
        0,
        (sum, item) => sum + item.total,
      );
      final totalQuantity = checkoutItems.fold<int>(
        0,
        (sum, item) => sum + item.qty,
      );

      context.push(
        AppRoutes.checkout,
        extra: SelectedCheckoutItems(
          items: checkoutItems,
          itemIds: checkoutItems.map((item) => item.id).toList(),
          subtotal: subtotal,
          totalQuantity: totalQuantity,
          extraCharges: updatedCart.extraCharges,
          deliveryType: _deliveryTypeFor(product),
        ),
      );
    } else {
      _showCalmErrorToast(context);
    }
  }

  /// Delivery bucket of the product: Quick ('30_min') for express products,
  /// Standard otherwise.
  String _deliveryTypeFor(Product product) => product.isExpress30
      ? CartCubit.deliveryTypeExpress
      : CartCubit.deliveryTypeStandard;

  void _showCalmErrorToast(BuildContext context) {
    AppErrorToast.show(context);
  }

  void _showOutOfStockSnackBar(String message) {
    AppToastMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFE53935),
        ),
      );
  }

  Cart? _getCartFromState(CartState state) {
    if (state is CartLoaded) return state.cart;
    if (state is CartOperationSuccess) return state.cart;
    if (state is AddingToCart) return state.currentCart;
    if (state is UpdatingCartItem) return state.currentCart;
    if (state is RemovingFromCart) return state.currentCart;
    if (state is CartLoading) return state.previousCart;
    return null;
  }

  Widget _buildImageGallery(Product product) {
    final urls = <String>[
      for (final ProductImage image in product.images ?? const <ProductImage>[])
        if (image.imageUrl != null && image.imageUrl!.isNotEmpty)
          image.imageUrl!,
    ];
    final primaryUrl = product.primaryImageUrl;
    if (urls.isEmpty && primaryUrl != null) urls.add(primaryUrl);

    if (urls.isEmpty) {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
        child: Container(
          height: 300,
          decoration: BoxDecoration(
            color: HomeDesign.tint(0),
            borderRadius: HomeDesign.cardRadius,
          ),
          child: const Center(
            child: Icon(
              Icons.image_not_supported_rounded,
              size: 48,
              color: HomeDesign.inkMuted,
            ),
          ),
        ),
      );
    }

    final current = _imageIndex.clamp(0, urls.length - 1);
    final discountLabel = _displayDiscountLabel(product);

    Widget networkImage(String url) => CachedNetworkImage(
      imageUrl: url,
      // Whole product, never cropped.
      fit: BoxFit.contain,
      placeholder: (context, url) => Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: HomeDesign.brandGreen,
        ),
      ),
      errorWidget: (context, url, error) => const Center(
        child: Icon(
          Icons.broken_image_rounded,
          size: 48,
          color: HomeDesign.inkMuted,
        ),
      ),
    );

    final mainImage = Container(
      decoration: BoxDecoration(
        borderRadius: HomeDesign.cardRadius,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4FAEE), Colors.white],
        ),
        border: Border.all(color: HomeDesign.line),
      ),
      child: ClipRRect(
        borderRadius: HomeDesign.cardRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _imagePageController,
              itemCount: urls.length,
              onPageChanged: (index) => setState(() => _imageIndex = index),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
                child: networkImage(urls[index]),
              ),
            ),
            if (discountLabel != null)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: HomeDesign.discountRed,
                    borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  ),
                  child: Text(
                    discountLabel,
                    style: HomeDesign.badge.copyWith(fontSize: 11.5),
                  ),
                ),
              ),
            if (urls.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < urls.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        width: i == current ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == current
                              ? HomeDesign.brandGreen
                              : const Color(0xFFCFD8D2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
      child: Column(
        children: [
          SizedBox(height: 300, child: mainImage),
          if (urls.length > 1) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 58,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: urls.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final selected = index == current;
                  return GestureDetector(
                    onTap: () => _imagePageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 58,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? HomeDesign.brandGreen
                              : HomeDesign.line,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: networkImage(urls[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceRow(BuildContext context, Product product) {
    final salePrice = _displaySalePrice(product);
    final originalPrice = _displayOriginalPrice(product);
    final hasDiscount =
        salePrice != null &&
        originalPrice != null &&
        salePrice < originalPrice;
    final discountLabel = _displayDiscountLabel(product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (salePrice != null)
              Text(
                '₹${_formatPrice(salePrice)}',
                style: HomeDesign.price.copyWith(fontSize: 28, height: 1),
              ),
            if (hasDiscount)
              Text(
                '₹${_formatPrice(originalPrice)}',
                style: HomeDesign.mrp.copyWith(fontSize: 13.5),
              ),
            if (discountLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: HomeDesign.discountRed,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                ),
                child: Text(
                  discountLabel,
                  style: HomeDesign.badge.copyWith(fontSize: 11.5),
                ),
              ),
          ],
        ),
        if (hasDiscount) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.savings_outlined,
                size: 16,
                color: HomeDesign.brandGreen,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  'You save ₹${_formatPrice(originalPrice - salePrice)}',
                  style: TextStyle(
                    color: HomeDesign.brandGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Delivery time, rating and stock as chips above the name.
  Widget _buildTopMetaRow(Product product) {
    final inStock = _effectiveInStock(product);
    final rating = product.ratingSummary;
    final l10n = AppLocalizations.of(context)!;

    Widget chip({
      required IconData icon,
      required Color iconColor,
      required Color background,
      required String label,
      Color? labelColor,
      Color? border,
    }) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
          border: border == null ? null : Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: labelColor ?? HomeDesign.ink,
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Only Quick products are delivered in minutes; Standard ones say so.
        chip(
          icon: product.isExpress30
              ? Icons.timer_rounded
              : Icons.local_shipping_rounded,
          iconColor: HomeDesign.brandGreen,
          background: _greenTint,
          label: product.isExpress30 ? '30 MINS Delivery' : 'Delivery Time: STANDARD',
          labelColor: HomeDesign.brandGreenDark,
        ),
        if (rating != null)
          chip(
            icon: Icons.star_rounded,
            iconColor: HomeDesign.starYellow,
            background: const Color(0xFFFFF6DD),
            label: '${rating.averageRating} (${rating.totalReviews} reviews)',
          ),
        chip(
          icon: inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
          iconColor: inStock ? HomeDesign.brandGreen : HomeDesign.discountRed,
          background: inStock ? Colors.white : const Color(0xFFFFEBEE),
          border: inStock ? HomeDesign.brandGreen : HomeDesign.discountRed,
          label: inStock ? l10n.inStock : l10n.outOfStock,
          labelColor: inStock ? HomeDesign.brandGreen : HomeDesign.discountRed,
        ),
      ],
    );
  }

  Widget _buildDeliveryAvailabilitySection(
    int productId, {
    int? variantId,
    bool isQuick = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: HomeDesign.brandGreen,
                size: 17,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.checkDeliveryAvailability,
                    style: HomeDesign.headerStrong.copyWith(fontSize: 15),
                  ),
                  const Text(
                    'Enter your pincode to see delivery options',
                    style: TextStyle(color: HomeDesign.inkSoft, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Icon(
              isQuick
                  ? Icons.delivery_dining_rounded
                  : Icons.local_shipping_rounded,
              size: 26,
              color: HomeDesign.orange,
            ),
            if (isQuick) ...[
            const SizedBox(width: 4),
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: HomeDesign.brandGreen, width: 1.5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '30',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: HomeDesign.brandGreen,
                    ),
                  ),
                  Text(
                    'min',
                    style: TextStyle(
                      fontSize: 7,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: HomeDesign.brandGreen,
                    ),
                  ),
                ],
              ),
            ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                onChanged: (value) {
                  // Reset result when the user edits the pincode
                  if (_deliveryCheckCubit.state is! DeliveryCheckInitial) {
                    _deliveryCheckCubit.reset();
                  }
                },
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.pin_drop_outlined,
                    color: HomeDesign.brandGreen,
                  ),
                  hintText: AppLocalizations.of(context)!.enterPincode,
                  hintStyle: const TextStyle(color: HomeDesign.inkMuted, fontSize: 13),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: HomeDesign.searchBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: HomeDesign.searchBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: HomeDesign.brandGreen,
                      width: 1.5,
                    ),
                  ),
                ),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            BlocBuilder<DeliveryCheckCubit, DeliveryCheckState>(
              builder: (context, state) {
                final isLoading = state is DeliveryCheckLoading;
                return SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final pincode = _pincodeController.text.trim();
                            if (pincode.length != 6) {
                              AppToastMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.invalidPincode,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                    ),
                                  ),
                                  backgroundColor: AppColors.error,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }
                            context.read<DeliveryCheckCubit>().check(
                              productId: productId,
                              pincode: pincode,
                              productVariantId: variantId,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: HomeDesign.brandGreen
                          .withValues(alpha: 0.6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            AppLocalizations.of(context)!.check,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
        // Result card
        BlocBuilder<DeliveryCheckCubit, DeliveryCheckState>(
          builder: (context, state) {
            if (state is DeliveryCheckInitial ||
                state is DeliveryCheckLoading) {
              return const SizedBox.shrink();
            }

            if (state is DeliveryCheckError) {
              return _buildDeliveryResultCard(
                icon: Icons.error_outline_rounded,
                iconColor: const Color(0xFFE53935),
                backgroundColor: const Color(0xFFFFEBEE),
                borderColor: const Color(0xFFEF9A9A),
                message: AppLocalizations.of(context)!.couldNotCheckDelivery,
                subMessage: null,
                isDeliverable: false,
              );
            }

            if (state is DeliveryCheckLoaded) {
              final r = state.result;
              return _buildDeliveryResultCard(
                icon: r.isDeliverable
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                iconColor: r.isDeliverable
                    ? HomeDesign.brandGreen
                    : const Color(0xFFE53935),
                backgroundColor: r.isDeliverable
                    ? const Color(0xFFE8F5E9)
                    : const Color(0xFFFFEBEE),
                borderColor: r.isDeliverable
                    ? HomeDesign.brandGreen
                    : const Color(0xFFEF9A9A),
                message: r.message,
                subMessage: r.vendor != null
                    ? AppLocalizations.of(
                        context,
                      )!.fulfilledBy(r.vendor!.shopName)
                    : null,
                isDeliverable: r.isDeliverable,
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
      ),
    );
  }

  Widget _buildDeliveryResultCard({
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required Color borderColor,
    required String message,
    required String? subMessage,
    required bool isDeliverable,
  }) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      style: TextStyle(
                        color: isDeliverable
                            ? const Color(0xFF1B5E20)
                            : const Color(0xFFB71C1C),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subMessage != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subMessage,
                        style: TextStyle(
                          color: isDeliverable
                              ? const Color(0xFF388E3C)
                              : const Color(0xFFE53935),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required Widget child,
    IconData icon = Icons.star_rounded,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(icon, title),
        const SizedBox(height: 10),
        child,
      ],
    );
  }

  /// Section title: green icon in a soft circle, then the title.
  Widget _buildSectionHeader(
    IconData icon,
    String title, {
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: HomeDesign.brandGreen),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: HomeDesign.headerStrong.copyWith(fontSize: 15),
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildDescriptionSection(BuildContext context, Product product) {
    final text =
        product.description ??
        product.shortDescription ??
        'No product details available.';
    final isLong = text.length > 120;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.description_rounded,
          AppLocalizations.of(context)!.description,
          trailing: isLong
              ? GestureDetector(
                  onTap: () => setState(
                    () => _descriptionExpanded = !_descriptionExpanded,
                  ),
                  child: Row(
                    children: [
                      Text(
                        _descriptionExpanded
                            ? 'Show less'
                            : AppLocalizations.of(context)!.readMore,
                        style: HomeDesign.viewAll.copyWith(fontSize: 13),
                      ),
                      Icon(
                        _descriptionExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_right_rounded,
                        color: HomeDesign.brandGreen,
                        size: 18,
                      ),
                    ],
                  ),
                )
              : null,
        ),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Text(
            text,
            maxLines: _descriptionExpanded ? null : 4,
            overflow: _descriptionExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: HomeDesign.body,
          ),
        ),
      ],
    );
  }

  /// Specifications built only from data the product already carries.
  List<Widget> _buildSpecificationsSection(Product product) {
    final variant = _selectedOrPreferredVariant(product);
    final rows = <MapEntry<String, String>>[];

    void add(String label, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        rows.add(MapEntry(label, value.trim()));
      }
    }

    add('Brand', product.brand?.name);
    add('Category', product.category?.name);
    add('SKU', variant?.sku);
    add('Weight', variant?.weight);
    add('Origin', product.origin);
    final dims = [variant?.length, variant?.width, variant?.height];
    if (dims.every((d) => d != null && d.trim().isNotEmpty)) {
      add('Dimensions', dims.map((d) => d!.trim()).join(' x '));
    }

    // Long text goes in a full-width card so it is not squeezed into half the screen.
    final wideRows = <MapEntry<String, String>>[];
    void addWide(String label, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        wideRows.add(MapEntry(label, value.trim()));
      }
    }

    addWide('Packaging', product.packaging);
    addWide('Sold by', product.vendorName);
    addWide('Seller address', product.vendorAddress);

    if (rows.isEmpty && wideRows.isEmpty) return const [];

    Widget card(List<MapEntry<String, String>> items) {
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HomeDesign.line),
        ),
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: i.isEven ? const Color(0xFFF8FBF8) : Colors.white,
                  border: i == items.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: HomeDesign.line),
                        ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        items[i].key,
                        style: const TextStyle(
                          color: HomeDesign.inkMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        items[i].value,
                        style: const TextStyle(
                          color: HomeDesign.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    final split = rows.length > 3;
    final half = (rows.length / 2).ceil();

    return [
      const SizedBox(height: 18),
      _buildSectionHeader(Icons.list_alt_rounded, 'Specifications'),
      const SizedBox(height: 10),
      if (rows.isNotEmpty && split)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: card(rows.sublist(0, half))),
            const SizedBox(width: 8),
            Expanded(child: card(rows.sublist(half))),
          ],
        )
      else if (rows.isNotEmpty)
        card(rows),
      if (rows.isNotEmpty && wideRows.isNotEmpty) const SizedBox(height: 8),
      if (wideRows.isNotEmpty) card(wideRows),
    ];
  }

  Widget _buildVariantsSection(Product product) {
    final variants = product.variants ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          Icons.inventory_2_rounded,
          AppLocalizations.of(context)!.selectVariant,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: variants.map((variant) {
            final attributes =
                variant.variantAttributes
                    ?.map((attr) => attr.attributeValue?.value)
                    .whereType<String>()
                    .toList() ??
                [];
            final label = attributes.isNotEmpty
                ? attributes.join(' • ')
                : variant.sku;
            final isSelected = _selectedVariant?.id == variant.id;
            final isInStock = variant.isAvailableForSale;
            final canSelectVariant =
                !variant.hasStockInfo || variant.isAvailableForSale;

            final Color background;
            final Color border;
            final Color textColor;
            if (!isInStock) {
              background = isSelected
                  ? const Color(0xFFFFEBEE)
                  : const Color(0xFFFFF5F5);
              border = isSelected
                  ? const Color(0xFFE53935)
                  : const Color(0xFFEF9A9A);
              textColor = const Color(0xFFB71C1C);
            } else if (isSelected) {
              background = HomeDesign.brandGreen;
              border = HomeDesign.brandGreen;
              textColor = Colors.white;
            } else {
              background = Colors.white;
              border = HomeDesign.line;
              textColor = HomeDesign.ink;
            }

            return GestureDetector(
              onTap: canSelectVariant
                  ? () {
                      setState(() {
                        _selectedVariant = variant;
                      });
                      // The delivery check was for the previous variant's stock.
                      if (_deliveryCheckCubit.state is! DeliveryCheckInitial) {
                        _deliveryCheckCubit.reset();
                      }
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border, width: 1.4),
                  boxShadow: isSelected && isInStock
                      ? [
                          BoxShadow(
                            color: HomeDesign.brandGreen.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13.5,
                        fontWeight: isSelected
                            ? FontWeight.w900
                            : FontWeight.w700,
                      ),
                    ),
                    if (!isInStock)
                      Text(
                        AppLocalizations.of(context)!.outOfStock,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  ProductVariant? _selectedOrPreferredVariant(Product product) {
    final variants = product.variants;
    if (variants == null || variants.isEmpty) return null;

    if (_selectedVariant != null) {
      for (final variant in variants) {
        if (variant.id == _selectedVariant!.id) {
          return variant;
        }
      }
    }

    return _preferredVariant(product);
  }

  ProductVariant? _preferredVariant(Product product) {
    final variants = product.variants;
    if (variants == null || variants.isEmpty) return null;

    for (final variant in variants) {
      if (variant.hasStockInfo && variant.isAvailableForSale) {
        return variant;
      }
    }

    if (product.inStock) {
      for (final variant in variants) {
        if (variant.isActive) {
          return variant;
        }
      }
    }

    return variants.first;
  }

  /// Cache each variant's human-readable label so cart/checkout/orders can
  /// display the selected variant without refetching product details.
  void _cacheVariantLabels(Product product) {
    for (final variant in product.variants ?? <ProductVariant>[]) {
      VariantCacheService.instance.cacheVariantLabel(
        variant.id,
        variant.variantLabel,
      );
    }
  }

  bool _effectiveInStock(Product product) {
    // Quick: a fresh server verdict outranks the stock flag carried over from the
    // listing the customer came from (which may belong to another address).
    if (product.isExpress30) {
      final verdict = _availabilityCubit.state;
      if (verdict.phase == QuickAvailabilityPhase.checked) {
        if (verdict.canOrder) return true;
        if (verdict.availability?.status == QuickAvailabilityStatus.outOfStock) {
          return false;
        }
      }
    }
    final selectedVariant = _selectedOrPreferredVariant(product);
    if (selectedVariant != null && selectedVariant.hasStockInfo) {
      return selectedVariant.isAvailableForSale;
    }

    return product.inStock;
  }

  String _effectiveOutOfStockMessage(Product product) {
    final selectedVariant = _selectedOrPreferredVariant(product);
    return (selectedVariant?.hasStockInfo == true
            ? selectedVariant?.outOfStockMessage
            : null) ??
        product.outOfStockMessage ??
        'This product is currently out of stock.';
  }

  num? _parsePriceValue(String? value) {
    if (value == null) return null;
    final normalized = value.trim();
    if (normalized.isEmpty) return null;
    return num.tryParse(normalized);
  }

  num? _displaySalePrice(Product product) {
    final selectedVariant = _selectedOrPreferredVariant(product);
    final variantSalePrice = _parsePriceValue(selectedVariant?.salePrice);
    if (variantSalePrice != null && variantSalePrice > 0) {
      return variantSalePrice;
    }

    final variantPrice = _parsePriceValue(selectedVariant?.price);
    if (variantPrice != null && variantPrice > 0) {
      return variantPrice;
    }

    return product.salePrice;
  }

  Widget _buildRatingSection(BuildContext context, Product product) {
    final rating = product.ratingSummary!;
    return _buildSection(
      context,
      title: AppLocalizations.of(context)!.ratings,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: HomeDesign.brandGreen,
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${rating.averageRating}',
                  style: HomeDesign.badge.copyWith(fontSize: 14),
                ),
                const SizedBox(width: 3),
                const Icon(Icons.star_rounded, color: Colors.white, size: 16),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '${rating.totalReviews} reviews',
              style: HomeDesign.body.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  num? _displayOriginalPrice(Product product) {
    final selectedVariant = _selectedOrPreferredVariant(product);
    final variantPrice = _parsePriceValue(selectedVariant?.price);
    if (variantPrice != null && variantPrice > 0) {
      return variantPrice;
    }

    return product.originalPrice;
  }

  String? _displayDiscountLabel(Product product) {
    final salePrice = _displaySalePrice(product);
    final originalPrice = _displayOriginalPrice(product);
    if (salePrice == null || originalPrice == null || salePrice >= originalPrice) {
      return null;
    }

    final discountPercentage =
        ((originalPrice - salePrice) / originalPrice * 100).round();
    if (discountPercentage <= 0) {
      return product.discountLabel;
    }

    return '$discountPercentage% OFF';
  }

  String _formatPrice(num value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(2);
  }

  String _selectedWeightLabel(Product product) {
    final selectedWeight = _selectedVariant?.weight;
    if (selectedWeight != null && selectedWeight.trim().isNotEmpty) {
      return selectedWeight;
    }

    for (final variant in product.variants ?? <ProductVariant>[]) {
      if (variant.weight != null && variant.weight!.trim().isNotEmpty) {
        return variant.weight!;
      }
    }

    return '1 unit';
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: HomeDesign.line),
            boxShadow: HomeDesign.cardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEFE3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 40,
                  color: HomeDesign.orange,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.failedToLoadProduct,
                textAlign: TextAlign.center,
                style: HomeDesign.sectionTitle.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: HomeDesign.body,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    // Reload the product that was opened (it used to always load id 1).
                    context.read<ProductCubit>().retryEcommerceProductDetails();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(
                    l10n.retry,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: HomeDesign.inkSoft),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(
                  MaterialLocalizations.of(context).backButtonTooltip,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Indian food mark: a green dot in a green box for veg, a red triangle in
/// a red box for non-veg.
class _FoodTypeMark extends StatelessWidget {
  final bool isVeg;

  const _FoodTypeMark({required this.isVeg});

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? const Color(0xFF1E9E4A) : const Color(0xFFD32F2F);
    return Tooltip(
      message: isVeg ? 'Veg' : 'Non-veg',
      child: Container(
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(3),
        ),
        child: isVeg
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              )
            : Transform.rotate(
                angle: -1.5708,
                child: Icon(Icons.play_arrow_rounded, size: 11, color: color),
              ),
      ),
    );
  }
}
