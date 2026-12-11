import 'package:taksh_e_commerce/core/analytics/meta_events.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/utils/delivery_charge_line.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/delivery_charge_by_shop.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/services/razorpay_service.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/quick_serviceability.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_event.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/payment_method_selection.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/placed_order_summary.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/pages/order_review_page.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/address_selector_widget.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_item_card.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/multi_order_notice.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_section_card.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/payment_method_selector_widget.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/price_breakdown_widget.dart';
import 'package:taksh_e_commerce/core/widgets/app_dialog.dart';

/// Main checkout page for completing order
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late RazorpayService _razorpayService;
  bool _isProcessingPayment = false;

  /// True once the order has been placed (or its payment is being verified).
  bool _orderAlreadyPlaced = false;

  /// Meta "checkout started" is sent once per visit, with the first bill.
  bool _metaCheckoutLogged = false;

  /// Bill shown last, for the Meta purchase value when the server sends no per-shop totals.
  double? _lastGrandTotal;
  int? _lastItemCount;

  /// Meta purchase for an order that is placed (cash) or paid (online). Never throws.
  void _logMetaPurchase(int? orderId, List<PlacedOrderSummary> placedOrders) {
    try {
      var amount = 0.0;
      var items = 0;
      for (final o in placedOrders) {
        amount += double.tryParse(o.grandTotal ?? '') ?? 0;
        items += o.itemsCount;
      }
      if (amount <= 0) amount = _lastGrandTotal ?? 0;
      final ids = placedOrders.isNotEmpty
          ? placedOrders.map((o) => o.id).join('_')
          : '${orderId ?? ''}';
      if (ids.isEmpty) return;
      MetaEvents.instance.purchase(
        orderKey: 'order_$ids',
        amount: amount,
        numItems: items > 0 ? items : _lastItemCount,
      );
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _razorpayService = RazorpayService();
    _razorpayService.initialize(
      onSuccess: _handleRazorpaySuccess,
      onFailure: _handleRazorpayFailure,
    );

    // Use addPostFrameCallback to ensure AddressBloc has time to load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureAddressesLoaded();
      _syncAddressSelection(context.read<AddressBloc>().state);
    });
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  void _ensureAddressesLoaded() {
    final addressState = context.read<AddressBloc>().state;
    if (addressState is AddressInitial || addressState is AddressError) {
      context.read<AddressBloc>().add(const LoadAddressesEvent());
    }
  }

  Address? _resolveCheckoutAddress(AddressState addressState) {
    if (addressState is! AddressesLoaded || addressState.addresses.isEmpty) {
      return null;
    }

    return addressState.selectedAddress ??
        addressState.defaultAddress ??
        addressState.addresses.first;
  }

  void _syncAddressSelection(AddressState addressState) {
    final resolvedAddress = _resolveCheckoutAddress(addressState);
    if (resolvedAddress == null) {
      return;
    }

    final checkoutBloc = context.read<CheckoutBloc>();
    if (checkoutBloc.selectedAddress != null) {
      return;
    }

    checkoutBloc.add(SelectAddressEvent(resolvedAddress));
  }

  /// Handle Razorpay payment success
  void _handleRazorpaySuccess(PaymentSuccessResponse response) {
    setState(() {
      _isProcessingPayment = false;
    });

    // Step 3: Verify payment with backend
    context.read<CheckoutBloc>().add(
      VerifyPaymentEvent(
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      ),
    );
  }

  /// Handle Razorpay payment failure
  void _handleRazorpayFailure(PaymentFailureResponse response) {
    setState(() {
      _isProcessingPayment = false;
    });

    // Navigate to payment failure page. The order already exists (it is unpaid), so its id
    // goes along: the failure page can then offer to pay it again instead of the cart.
    // (The route reads these from the query string; an `extra` map was never read.)
    context.push(
      AppRoutes.paymentFailedPath(
        orderId: context.read<CheckoutBloc>().lastPlacedOrderId,
        errorCode: response.code?.toString(),
        errorMessage: response.message,
      ),
    );
  }

  /// Process checkout and open the order review page.
  ///
  /// The review page is pushed via [Navigator] (not go_router) so that
  /// the existing [CheckoutBloc] instance is shared between the checkout
  /// page and the review page. This lets the checkout page continue to
  /// own the Razorpay flow and the post-placement navigation.
  Future<void> _processCheckout() async {
    if (_isProcessingPayment) return;

    final checkoutBloc = context.read<CheckoutBloc>();
    final state = checkoutBloc.state;

    // Ensure we have calculated checkout
    if (state is! CheckoutCalculated) {
      AppToastMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait for checkout calculation'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Quick is only allowed when the server confirmed the address.
    if (checkoutBloc.isQuickBlocked) {
      AppErrorToast.show(
        context,
        message: checkoutBloc.quickBlockMessage ??
            AppLocalizations.of(context)!.quickCheckoutUnavailable,
      );
      return;
    }

    // Standard: some shop of the cart does not deliver to this address.
    if (checkoutBloc.isStandardBlocked) {
      AppErrorToast.show(context, message: checkoutBloc.standardBlockMessage);
      return;
    }

    if (checkoutBloc.selectedAddress == null) {
      AppToastMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a delivery address'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Go Live: re-check the cart for THIS address right before the order. A failed check stops
    // here too (it is never read as "available").
    if (!await _cartDeliverable(checkoutBloc)) return;
    if (!mounted) return;

    final calculatedState = state;
    final reviewData = OrderReviewData(
      items: calculatedState.summary.items,
      address: calculatedState.summary.selectedAddress,
      deliveryOption: calculatedState.summary.deliveryOption,
      priceBreakdown: calculatedState.summary.priceBreakdown,
      paymentMethod: checkoutBloc.selectedPaymentMethod,
      extraCharges: checkoutBloc.extraChargesForReview,
      deliveryEstimated: calculatedState.deliveryEstimated,
    );

    setState(() {
      _isProcessingPayment = false;
    });

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider<CheckoutBloc>.value(
          value: checkoutBloc,
          child: OrderReviewPage(data: reviewData),
        ),
      ),
    );
  }

  /// G5 for the chosen address and delivery type. False (with a message) when something in the
  /// cart cannot be delivered or the check could not be made.
  Future<bool> _cartDeliverable(CheckoutBloc checkoutBloc) async {
    final addressId = int.tryParse(checkoutBloc.selectedAddress?.id ?? '');
    final pincode = checkoutBloc.selectedAddress?.location.postalCode?.trim();
    if (addressId == null && (pincode == null || pincode.isEmpty)) return true;
    try {
      final lines = await GoLiveApi.shared.checkCart(
        addressId: addressId,
        pincode: addressId == null ? pincode : null,
        deliveryType: checkoutBloc.selectedDeliveryOption?.type == '30_min' ? '30_min' : 'normal',
      );
      if (!mounted) return false;
      if (lines.notDeployed) return true;
      if (lines.isEmpty || lines.blocksCheckout) {
        final first = lines.unavailable.isNotEmpty ? lines.unavailable.first.message : '';
        AppErrorToast.show(
          context,
          message: first.isNotEmpty
              ? first
              : 'We could not confirm delivery for your cart. Please try again.',
        );
        return false;
      }
      return true;
    } on GoLiveException catch (e) {
      if (mounted) AppErrorToast.show(context, message: e.message);
      return false;
    }
  }

  /// The server refused the order because the total changed: nothing was placed. The bill on
  /// this page is already the reloaded one.
  Future<void> _showTotalChangedDialog(String message) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AppAlertDialog(
        tone: AppDialogTone.info,
        iconData: Icons.receipt_long_rounded,
        title: const Text('Total changed'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _navigateToQuickDeliveryTracking({
    required int orderId,
    String? orderNumber,
  }) {
    final selectedAddress = context.read<CheckoutBloc>().selectedAddress;
    final customerLat = selectedAddress?.location.latitude;
    final customerLng = selectedAddress?.location.longitude;

    context.go(
      AppRoutes.quickDeliveryTracking(
        orderId.toString(),
        customerLat: customerLat,
        customerLng: customerLng,
        orderNumber: orderNumber,
      ),
    );
  }

  void _navigateToOrderPlaced({
    required int orderId,
    String? orderNumber,
    required String paymentMethod,
    List<PlacedOrderSummary> placedOrders = const [],
  }) {
    context.go(
      AppRoutes.orderPlacedPath(
        orderId: orderId,
        orderNumber: orderNumber,
        paymentMethod: paymentMethod,
        placedOrders: placedOrders.map((o) => o.toJson()).toList(),
      ),
    );
  }

  /// Pop the order review page if it is on the navigator stack.
  ///
  /// The review page is pushed via [Navigator] on top of the checkout
  /// page, so it must be dismissed before navigating to a top-level
  /// route (e.g. the order placed page) so the navigation stack is
  /// clean for the success page.
  void _popOrderReviewIfPresent() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, kCheckoutPageBg),
      body: Container(
        decoration: BoxDecoration(color: AppBackground.scaffold(context, kCheckoutPageBg)),
        child: MultiBlocListener(
        listeners: [
          BlocListener<CheckoutBloc, CheckoutState>(
            listener: (context, state) {
              // Once the order exists (placed, or its payment is being verified) a later
              // error must not send the user to the cart: the cart was emptied by the order,
              // and the order itself (and its payment status) is in My Orders.
              if (state is OrderPlaced || state is PaymentVerifying) {
                _orderAlreadyPlaced = true;
              }

              // Meta: checkout started (once), and the bill kept for the purchase value.
              if (state is CheckoutCalculated) {
                _lastGrandTotal = state.summary.priceBreakdown.grandTotal;
                _lastItemCount = state.summary.items.fold<int>(0, (n, i) => n + i.qty);
                if (!_metaCheckoutLogged) {
                  _metaCheckoutLogged = true;
                  MetaEvents.instance.initiateCheckout(
                    total: _lastGrandTotal,
                    numItems: _lastItemCount,
                  );
                }
              }

              // 409 total_changed: the order was NOT placed. Show the reloaded bill and the
              // server's message; the customer confirms again with the Place order button.
              if (state is CheckoutCalculated && state.totalChangedMessage != null) {
                setState(() {
                  _isProcessingPayment = false;
                });
                _popOrderReviewIfPresent();
                _showTotalChangedDialog(state.totalChangedMessage!);
                return;
              }

              if (state is CheckoutError) {
                setState(() {
                  _isProcessingPayment = false;
                });
                final orderAlreadyPlaced = _orderAlreadyPlaced;
                _orderAlreadyPlaced = false;

                // Show the specific server error message (e.g.
                // "Insufficient stock available") so the user knows
                // why the order failed, instead of a generic toast.
                final isQuickServiceabilityError =
                    isQuickServiceabilityCode(state.code);
                AppErrorToast.show(
                  context,
                  message: state.message.isEmpty && isQuickServiceabilityError
                      ? AppLocalizations.of(context)!.quickCheckoutUnavailable
                      : state.message,
                );

                // Pop the review page (if it's on the stack) so the
                // checkout page can be the one to handle the redirect.
                _popOrderReviewIfPresent();

                // Quick refused for this address: stay on checkout (the user
                // can change the address or switch to Standard delivery).
                if (isQuickServiceabilityError) return;

                // Navigate to cart page after showing error so the
                // user can adjust quantities or remove out-of-stock
                // items before retrying.
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (context.mounted) {
                    context.go(
                      orderAlreadyPlaced ? AppRoutes.orders : AppRoutes.cart,
                    );
                  }
                });
              } else if (state is OrderCreated) {
                final isQuickDelivery =
                    state.order.deliveryType == '30_min' ||
                    state.order.isExpress;

                if (isQuickDelivery) {
                  _navigateToQuickDeliveryTracking(
                    orderId: state.order.id,
                    orderNumber: state.order.orderNumber,
                  );
                } else {
                  _navigateToOrderPlaced(
                    orderId: state.order.id,
                    orderNumber: state.order.orderNumber,
                    paymentMethod:
                        context
                            .read<CheckoutBloc>()
                            .selectedPaymentMethod
                            .type
                            .value,
                  );
                }
              } else if (state is OrderPlaced) {
                // Pop the review page (if it's on the stack) so the
                // checkout page is back on top before we proceed.
                _popOrderReviewIfPresent();

                final paymentMethod =
                    context.read<CheckoutBloc>().selectedPaymentMethod;
                if (paymentMethod.type == PaymentMethodType.cod) {
                  _logMetaPurchase(state.orderId, state.placedOrders);
                  // COD: order is complete, show the success page
                  _navigateToOrderPlaced(
                    orderId: state.orderId,
                    orderNumber: state.orderNumber,
                    paymentMethod: paymentMethod.type.value,
                    placedOrders: state.placedOrders,
                  );
                } else {
                  // Online: dispatch initiate payment
                  context.read<CheckoutBloc>().add(
                    InitiatePaymentEvent(state.orderId),
                  );
                }
              } else if (state is PaymentInitiated) {
                // Online payment flow - Step 2 complete, open Razorpay checkout
                // SECURITY: razorpayKey comes from backend, not from .env

                if (state.razorpayKey == null || state.razorpayKey!.isEmpty) {
                  setState(() {
                    _isProcessingPayment = false;
                  });
                  AppErrorToast.show(context);
                  return;
                }

                _razorpayService.openCheckout(
                  razorpayOrderId: state.razorpayOrderId,
                  amountInPaise: state.amountInPaise,
                  razorpayKey: state.razorpayKey!,
                  orderNumber: state.razorpayOrderId,
                );
              } else if (state is PaymentVerified) {
                // Online payment flow - Step 3 complete, navigate to success
                setState(() {
                  _isProcessingPayment = false;
                });
                _logMetaPurchase(state.orderId, state.placedOrders);

                final orderId = state.orderId;
                // Several shops' orders are listed together on the order-placed page,
                // also for Quick (the tracking page follows a single order).
                if (orderId != null &&
                    state.isQuickDelivery &&
                    state.placedOrders.length < 2) {
                  _navigateToQuickDeliveryTracking(
                    orderId: orderId,
                    orderNumber: state.orderNumber,
                  );
                } else if (orderId != null) {
                  _navigateToOrderPlaced(
                    orderId: orderId,
                    orderNumber: state.orderNumber,
                    paymentMethod: PaymentMethodType.online.value,
                    placedOrders: state.placedOrders,
                  );
                } else {
                  context.go(AppRoutes.orders);
                }
              } else if (state is CheckoutInvalid) {
                AppErrorToast.show(context);
              }
            },
          ),
          BlocListener<AddressBloc, AddressState>(
            listener: (context, state) {
              _syncAddressSelection(state);
            },
          ),
        ],
        child: BlocBuilder<CheckoutBloc, CheckoutState>(
          // CheckoutError is included so the spinner is replaced by the page again when
          // an order is refused and the user stays here (e.g. Quick not serviceable).
          buildWhen: (previous, current) =>
              current is OrderCreating ||
              current is CheckoutError ||
              (current is CheckoutCalculated && current.totalChangedMessage != null),
          builder: (context, state) {
            final header = _CheckoutHeader(
              title: AppLocalizations.of(context)!.checkout,
              subtitle: 'Review your order and complete payment',
              onBack: () => Navigator.of(context).maybePop(),
            );

            if (state is OrderCreating) {
              return Column(
                children: [
                  header,
                  Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                header,
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OrderItemsSection(),
                        SizedBox(height: 12),
                        _SectionInset(child: AddressSelectorWidget()),
                        SizedBox(height: 12),
                        _SectionInset(child: PaymentMethodSelectorWidget()),
                        SizedBox(height: 12),
                        _SectionInset(child: _PriceBreakdownSection()),
                      ],
                    ),
                  ),
                ),
                const _CheckoutBottomBar(),
              ],
            );
          },
        ),
        ),
      ),
    );
  }
}

/// Separate widget for order items section - rebuilds only when CheckoutCalculated changes
class _OrderItemsSection extends StatefulWidget {
  const _OrderItemsSection();

  @override
  State<_OrderItemsSection> createState() => _OrderItemsSectionState();
}

class _OrderItemsSectionState extends State<_OrderItemsSection> {
  bool _showItemDetails = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          current is CheckoutInitial ||
          current is CheckoutCalculated ||
          current is CheckoutCalculating,
      builder: (context, state) {
        if (state is! CheckoutCalculated) {
          // Check if we're waiting for address selection
          final addressState = context.watch<AddressBloc>().state;
          if (addressState is AddressesLoaded &&
              addressState.addresses.isEmpty) {
            return Container(
              width: double.infinity,
              decoration: checkoutCardDecoration(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_off_rounded,
                        size: 30,
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Please add a delivery address to continue',
                      style: HomeDesign.headerStrong.copyWith(fontSize: 15),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Container(
            width: double.infinity,
            decoration: checkoutCardDecoration(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      color: HomeDesign.brandGreen,
                      strokeWidth: 2.6,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context)!.loadingOrderDetails,
                      style: HomeDesign.body,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final items = state.summary.items;
        final first = items.isNotEmpty ? items.first : null;

        return Container(
          width: double.infinity,
          decoration: checkoutCardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckoutSectionTitle(
                icon: Icons.shopping_bag_rounded,
                title: AppLocalizations.of(context)!.itemsCount(items.length),
              ),
              const Divider(height: 1, color: HomeDesign.line),
              // Items from several shops: one order is placed per shop.
              MultiOrderNotice(items: items),
              InkWell(
                onTap: () => setState(() => _showItemDetails = !_showItemDetails),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: first == null
                      ? Text(AppLocalizations.of(context)!.itemsCount(0))
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: HomeDesign.tint(
                                  first.productName.hashCode.abs(),
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: HomeDesign.line),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: first.image != null
                                    ? Image.network(
                                        first.image!,
                                        width: 52,
                                        height: 52,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                _itemPlaceholder(context),
                                      )
                                    : _itemPlaceholder(context),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 2,
                                          ),
                                          child: Text(
                                            first.productName,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: HomeDesign.productName
                                                .copyWith(fontSize: 13.5),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 26,
                                        height: 26,
                                        decoration: BoxDecoration(
                                          color: HomeDesign.brandGreenSoft,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _showItemDetails
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons
                                                  .keyboard_arrow_down_rounded,
                                          color: HomeDesign.brandGreen,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    first.variantName != null &&
                                            first.variantName!.trim().isNotEmpty
                                        ? first.variantName!
                                        : AppLocalizations.of(
                                            context,
                                          )!.sku(first.sku),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: HomeDesign.caption,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '₹${first.price}',
                                          style: HomeDesign.price.copyWith(
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: HomeDesign.brandGreenSoft,
                                          borderRadius: BorderRadius.circular(
                                            HomeDesign.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          'Qty: ${first.qty}',
                                          style: HomeDesign.tag.copyWith(
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              if (_showItemDetails) ...[
                const Divider(height: 1, color: HomeDesign.line),
                ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, color: HomeDesign.line),
                  itemBuilder: (context, index) {
                    return CheckoutItemCard(item: items[index]);
                  },
                ),
                const Divider(height: 1, color: HomeDesign.line),
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                    child: TextButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.edit_rounded, size: 15),
                      label: Text(AppLocalizations.of(context)!.edit),
                      style: TextButton.styleFrom(
                        foregroundColor: HomeDesign.brandGreen,
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _itemPlaceholder(BuildContext context) {
    return const SizedBox(
      width: 52,
      height: 52,
      child: Icon(
        Icons.image_not_supported_rounded,
        size: 20,
        color: HomeDesign.inkMuted,
      ),
    );
  }
}

/// Separate widget for price breakdown - rebuilds only when CheckoutCalculated changes
class _PriceBreakdownSection extends StatelessWidget {
  const _PriceBreakdownSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          current is CheckoutInitial || current is CheckoutCalculated,
      builder: (context, state) {
        if (state is CheckoutCalculated) {
          final bloc = context.read<CheckoutBloc>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PriceBreakdownWidget(
                priceBreakdown: state.summary.priceBreakdown,
                extraCharges: bloc.extraChargesForReview,
                deliveryEstimated: state.deliveryEstimated,
              ),
              // The server's per-shop delivery charge for the chosen address (display only).
              if (hasDeliveryChargeLine(bloc.extraChargesForReview))
                DeliveryChargeByShop(
                  deliveryType: bloc.selectedDeliveryOption?.type == '30_min' ? '30_min' : 'normal',
                  addressId: bloc.selectedAddress?.id,
                ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

/// Separate widget for bottom bar - rebuilds only when necessary
class _CheckoutBottomBar extends StatelessWidget {
  const _CheckoutBottomBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          current is CheckoutInitial ||
          current is CheckoutCalculated ||
          current is OrderCreating ||
          current is PaymentInitiating,
      builder: (context, state) {
        final canPlaceOrder = state is CheckoutCalculated;
        final double grandTotal = canPlaceOrder
            ? state.summary.priceBreakdown.grandTotal
            : 0.0;
        final isProcessing =
            state is OrderCreating ||
            state is PaymentInitiating ||
            (context
                    .findAncestorStateOfType<_CheckoutPageState>()
                    ?._isProcessingPayment ??
                false);
        final paymentMethod = context
            .read<CheckoutBloc>()
            .selectedPaymentMethod;

        // Check if we have addresses
        final addressState = context.watch<AddressBloc>().state;
        final hasNoAddresses =
            addressState is AddressesLoaded && addressState.addresses.isEmpty;

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Stack(
            children: [
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IntrinsicWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.totalAmount,
                              style: HomeDesign.caption.copyWith(
                                fontSize: 12.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hasNoAddresses
                                  ? '₹0.00'
                                  : '₹${grandTotal.toStringAsFixed(2)}',
                              style: HomeDesign.price.copyWith(fontSize: 20),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _PlaceOrderButton(
                          enabled:
                              canPlaceOrder &&
                              !isProcessing &&
                              !hasNoAddresses &&
                              !context.read<CheckoutBloc>().isQuickBlocked &&
                              !context.read<CheckoutBloc>().isStandardBlocked,
                          isProcessing: isProcessing,
                          hasNoAddresses: hasNoAddresses,
                          isCod: paymentMethod.type == PaymentMethodType.cod,
                          onTap: () => context
                              .findAncestorStateOfType<_CheckoutPageState>()
                              ?._processCheckout(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlaceOrderButton extends StatelessWidget {
  final bool enabled;
  final bool isProcessing;
  final bool hasNoAddresses;
  final bool isCod;
  final VoidCallback onTap;

  const _PlaceOrderButton({
    required this.enabled,
    required this.isProcessing,
    required this.hasNoAddresses,
    required this.isCod,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = hasNoAddresses
        ? l10n.addAddress
        : (isCod ? l10n.placeOrder : l10n.proceedToPay);

    // Cash on delivery places the order (green); online goes on to pay (orange).
    final accent = isCod || hasNoAddresses ? HomeDesign.brandGreen : HomeDesign.orange;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: enabled ? accent : accent.withOpacity(0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Center(
            child: isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!hasNoAddresses) ...[
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Wraps a section card; the cards share the page's side margin (no extra inset).
class _SectionInset extends StatelessWidget {
  final Widget child;

  const _SectionInset({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: child,
    );
  }
}

/// White checkout app bar: back button, title and subtitle.
class _CheckoutHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  const _CheckoutHeader({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: HomeDesign.line)),
      ),
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: HomeDesign.ink,
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: HomeDesign.headerStrong.copyWith(fontSize: 17),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: HomeDesign.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 14),
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user_rounded,
                size: 18,
                color: HomeDesign.brandGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
