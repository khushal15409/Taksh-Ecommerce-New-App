import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/utils/delivery_charge_line.dart';
import 'package:taksh_e_commerce/core/utils/delivery_estimate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/extra_charge.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/delivery_option.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/payment_method_selection.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/price_breakdown.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_item_card.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/multi_order_notice.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Immutable snapshot of the checkout data used by the review page.
///
/// The page does not read directly from [CheckoutBloc]; it consumes a
/// pre-computed snapshot so it can be pushed on top of the checkout page
/// via [Navigator] (sharing the bloc for state changes only).
class OrderReviewData {
  final List<CartItem> items;
  final Address? address;
  final DeliveryOption deliveryOption;
  final PriceBreakdown priceBreakdown;
  final PaymentMethodSelection paymentMethod;
  final List<ExtraCharge> extraCharges;

  /// The delivery charge is only an estimate (no chosen address yet).
  final bool deliveryEstimated;

  const OrderReviewData({
    required this.items,
    required this.address,
    required this.deliveryOption,
    required this.priceBreakdown,
    required this.paymentMethod,
    required this.extraCharges,
    this.deliveryEstimated = false,
  });
}

/// Light page background behind the review cards.

/// Soft shadow shared by the review cards.
const List<BoxShadow> _kReviewShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
];

bool _isLight(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light;

/// White rounded shadow card in light mode; the theme card colour in dark mode.
BoxDecoration _reviewCardDecoration(BuildContext context) {
  final light = _isLight(context);
  return BoxDecoration(
    color: light ? Colors.white : Theme.of(context).cardColor,
    borderRadius: HomeDesign.cardRadius,
    border: light ? Border.all(color: HomeDesign.line) : null,
    boxShadow: light
        ? _kReviewShadow
        : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
  );
}

/// Page for reviewing order details before confirming the order.
///
/// Pushed on top of the checkout page via [Navigator]. Reads
/// processing state from the shared [CheckoutBloc]; navigation after
/// order placement is handled by the parent checkout page listener.
class OrderReviewPage extends StatefulWidget {
  final OrderReviewData data;

  const OrderReviewPage({super.key, required this.data});

  @override
  State<OrderReviewPage> createState() => _OrderReviewPageState();
}

class _OrderReviewPageState extends State<OrderReviewPage> {
  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      // Nothing to go back to (e.g. the screen was restored): reopen checkout for the same
      // delivery bucket; it is rebuilt from the server cart.
      final deliveryType =
          context.read<CheckoutBloc>().selectedDeliveryOption?.type == '30_min'
          ? '30_min'
          : 'normal';
      context.go('${AppRoutes.checkout}?deliveryType=$deliveryType');
    }
  }

  void _handleConfirm() {
    final state = context.read<CheckoutBloc>().state;
    if (state is! CheckoutCalculated) {
      return;
    }
    context.read<CheckoutBloc>().add(const PlaceOrderEvent());
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final light = _isLight(context);
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.orderReview,
          style: light ? HomeDesign.headerStrong.copyWith(fontSize: 17) : null,
        ),
        centerTitle: false,
        backgroundColor: light
            ? Colors.white
            : Theme.of(context).appBarTheme.backgroundColor,
        surfaceTintColor: light ? Colors.white : null,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: light
            ? HomeDesign.ink
            : Theme.of(context).appBarTheme.foregroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _handleBack,
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: light
              ? Colors.transparent
              : Theme.of(context).scaffoldBackgroundColor,
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDescriptionCard(context),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppLocalizations.of(context)!.deliveryAddress,
                      icon: Icons.location_on_rounded,
                      child: _buildAddress(context, data.address),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppLocalizations.of(context)!.deliveryType,
                      icon: Icons.local_shipping_rounded,
                      child: _buildDelivery(context, data.deliveryOption, data.extraCharges),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppLocalizations.of(context)!.itemsCount(
                        data.items.length,
                      ),
                      icon: Icons.shopping_bag_rounded,
                      child: _buildItems(context, data.items),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppLocalizations.of(context)!.payment,
                      icon: data.paymentMethod.type == PaymentMethodType.cod
                          ? Icons.money_rounded
                          : Icons.payment_rounded,
                      child: _buildPayment(context, data.paymentMethod),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppLocalizations.of(context)!.orderSummaryTitle,
                      icon: Icons.summarize_rounded,
                      child: _PriceBreakdownView(
                        priceBreakdown: data.priceBreakdown,
                        extraCharges: data.extraCharges,
                        deliveryEstimated: data.deliveryEstimated,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildConfirmBar(context, data),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context) {
    final light = _isLight(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _reviewCardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: light
                  ? HomeDesign.brandGreenSoft
                  : HomeDesign.brandGreen.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 20,
              color: light ? HomeDesign.brandGreen : Colors.green[300],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.reviewOrderDescription,
              style: light
                  ? HomeDesign.body
                  : Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddress(BuildContext context, Address? address) {
    final light = _isLight(context);
    if (address == null) {
      return Text(
        AppLocalizations.of(context)!.addAddressToContinue,
        style: light
            ? HomeDesign.body
            : TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          address.recipientName.isNotEmpty
              ? address.recipientName
              : address.displayLabel,
          style: light
              ? HomeDesign.headerStrong.copyWith(fontSize: 15)
              : Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
        ),
        if (address.recipientPhone.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            address.recipientPhone,
            style: light
                ? HomeDesign.caption.copyWith(fontSize: 12.5)
                : Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 6),
        Text(
          _formatAddress(address),
          style: light
              ? HomeDesign.body
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildDelivery(
    BuildContext context,
    DeliveryOption option,
    List<ExtraCharge> extraCharges,
  ) {
    final light = _isLight(context);
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          option.displayName,
          style: light
              ? HomeDesign.productName.copyWith(fontSize: 14.5)
              : Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
        ),
        if (hasDeliveryChargeLine(extraCharges))
          // the delivery charge is its own line in the bill below; never "FREE" next to it
          const SizedBox.shrink()
        else if (option.chargesInRupees > 0)
          Text(
            '₹${option.chargesInRupees.toStringAsFixed(2)}',
            style: light
                ? HomeDesign.productName.copyWith(fontSize: 14)
                : Theme.of(context).textTheme.bodyMedium,
          )
        else
          const _FreePill(),
      ],
    );
    // Standard delivery arrives in days: say which. Quick shows no date.
    if (option.isExpress) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [row, const DeliveryEstimateBanner(compact: true)],
    );
  }

  Widget _buildItems(BuildContext context, List<CartItem> items) {
    return Column(
      children: [
        // Items from several shops: one order is placed per shop.
        MultiOrderNotice(items: items),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: HomeDesign.line),
          CheckoutItemCard(item: items[i]),
        ],
      ],
    );
  }

  Widget _buildPayment(
    BuildContext context,
    PaymentMethodSelection paymentMethod,
  ) {
    final light = _isLight(context);
    // The chosen method, shown as a selected option: green border on a soft green fill.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: light
            ? HomeDesign.brandGreenSoft
            : HomeDesign.brandGreen.withOpacity(0.15),
        borderRadius: HomeDesign.tileRadius,
        border: Border.all(
          color: light ? HomeDesign.brandGreen : Colors.green[300]!,
          width: 1.6,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: light ? Colors.white : Theme.of(context).cardColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              paymentMethod.type == PaymentMethodType.cod
                  ? Icons.payments_rounded
                  : Icons.account_balance_wallet_rounded,
              size: 18,
              color: light ? HomeDesign.brandGreen : Colors.green[300],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paymentMethod.type.displayName,
                  style: light
                      ? HomeDesign.productName.copyWith(fontSize: 14.5)
                      : Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                ),
                const SizedBox(height: 2),
                Text(
                  paymentMethod.description,
                  style: light
                      ? HomeDesign.caption
                      : Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.check_circle_rounded,
            color: light ? HomeDesign.brandGreen : Colors.green[300],
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmBar(BuildContext context, OrderReviewData data) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          current is CheckoutCalculated || current is OrderCreating,
      builder: (context, state) {
        final isProcessing = state is OrderCreating;
        final grandTotal = data.priceBreakdown.grandTotalInRupees;
        final light = _isLight(context);

        return Container(
          decoration: BoxDecoration(
            color: light ? Colors.white : Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: SafeArea(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.totalAmount,
                        style: light
                            ? HomeDesign.caption.copyWith(fontSize: 12.5)
                            : Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${grandTotal.toStringAsFixed(2)}',
                        style: light
                            ? HomeDesign.price.copyWith(fontSize: 20)
                            : Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange[300],
                                ),
                        maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: isProcessing ? null : _handleConfirm,
                  icon: isProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: Text(
                    isProcessing
                        ? AppLocalizations.of(context)!.confirmingOrder
                        : AppLocalizations.of(context)!.confirmOrder,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        light ? HomeDesign.orange : AppColors.secondaryGreenDark,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: light
                        ? HomeDesign.orange.withOpacity(0.6)
                        : null,
                    disabledForegroundColor: light ? Colors.white : null,
                    elevation: 0,
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatAddress(Address address) {
    final parts = <String>[
      address.addressLine1,
      if (address.addressLine2 != null && address.addressLine2!.isNotEmpty)
        address.addressLine2!,
      if (address.landmark != null && address.landmark!.isNotEmpty)
        address.landmark!,
      address.location.city ?? '',
      address.location.state ?? '',
      address.location.postalCode ?? '',
    ].where((part) => part.trim().isNotEmpty).toList();

    return parts.join(', ');
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final light = _isLight(context);
    return Container(
      width: double.infinity,
      decoration: _reviewCardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: light
                        ? HomeDesign.brandGreenSoft
                        : HomeDesign.brandGreen.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 17,
                    color: light ? HomeDesign.brandGreen : Colors.green[300],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: light
                        ? HomeDesign.headerStrong.copyWith(fontSize: 15.5)
                        : Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: light ? HomeDesign.line : null),
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }
}

class _PriceBreakdownView extends StatelessWidget {
  final PriceBreakdown priceBreakdown;
  final List<ExtraCharge> extraCharges;
  final bool deliveryEstimated;

  const _PriceBreakdownView({
    required this.priceBreakdown,
    this.extraCharges = const [],
    this.deliveryEstimated = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row(context, l10n.itemTotal, priceBreakdown.itemTotalInRupees),
        const SizedBox(height: 8),
        if (!hasDeliveryChargeLine(extraCharges))
          _row(
            context,
            l10n.deliveryCharges,
            priceBreakdown.deliveryChargesInRupees,
            isFree: priceBreakdown.deliveryCharges == 0,
          ),
        if (priceBreakdown.totalTax > 0) ...[
          const SizedBox(height: 8),
          _row(
            context,
            '${l10n.cgst} + ${l10n.sgst}',
            priceBreakdown.totalTaxInRupees,
          ),
        ],
        // A coupon arrives as a discount line in extraCharges (with its code); the generic
        // discount row is only for a discount that has no line of its own, so one discount
        // is never listed twice.
        if (priceBreakdown.discount > 0 &&
            !extraCharges.any((charge) => charge.isDiscount)) ...[
          const SizedBox(height: 8),
          _row(
            context,
            l10n.discountLabel,
            -priceBreakdown.discountInRupees,
            isDiscount: true,
          ),
        ],
        for (final charge in extraCharges) ...[
          const SizedBox(height: 8),
          _row(
            context,
            charge.label,
            charge.amount.toDouble(),
            isDiscount: charge.isDiscount,
          ),
        ],
        if (deliveryEstimated) const EstimatedDeliveryNote(),
        const SizedBox(height: 12),
        // Highlighted total.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? HomeDesign.brandGreenSoft
                : HomeDesign.brandGreen.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _row(
            context,
            l10n.totalAmount,
            priceBreakdown.grandTotalInRupees,
            isTotal: true,
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    double amount, {
    bool isTotal = false,
    bool isFree = false,
    bool isDiscount = false,
  }) {
    final light = Theme.of(context).brightness == Brightness.light;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: isTotal
                ? (light
                    ? HomeDesign.headerStrong
                    : Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ))
                : (light
                    ? HomeDesign.body
                    : Theme.of(context).textTheme.bodyMedium),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        if (isFree)
          const _FreePill()
        else
          Text(
            '${isDiscount ? '- ' : ''}₹${amount.abs().toStringAsFixed(2)}',
            style: isTotal
                ? (light
                    ? HomeDesign.price.copyWith(
                        fontSize: 18,
                        color: HomeDesign.brandGreen,
                      )
                    : Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryOrange,
                        ))
                : (light
                    ? HomeDesign.productName.copyWith(
                        fontSize: 13.5,
                        color: isDiscount
                            ? HomeDesign.brandGreen
                            : HomeDesign.ink,
                      )
                    : Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDiscount ? AppColors.secondaryGreen : null,
                          fontWeight: isDiscount ? FontWeight.w600 : null,
                        )),
          ),
      ],
    );
  }
}

/// Small green "FREE" pill used next to free delivery.
class _FreePill extends StatelessWidget {
  const _FreePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: HomeDesign.brandGreen,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Text(
        AppLocalizations.of(context)!.free,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
