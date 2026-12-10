import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/money_format.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/payment_method_selection.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/placed_order_summary.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Light page background behind the cards.

/// Soft shadow shared by the cards on this page.
const List<BoxShadow> _kPlacedShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
];

/// Page displayed after an order is placed successfully.
/// Shows a back button in the top-left that navigates to the My Orders
/// tab, allowing the user to return to the normal app flow.
class OrderPlacedPage extends StatelessWidget {
  final int orderId;
  final String? orderNumber;
  final String? paymentMethod;

  /// Every order the checkout created. More than one when the cart had items from
  /// several shops; then all of them are listed instead of a single order number.
  final List<PlacedOrderSummary> placedOrders;

  const OrderPlacedPage({
    super.key,
    required this.orderId,
    this.orderNumber,
    this.paymentMethod,
    this.placedOrders = const [],
  });

  bool get _isMultiOrder => placedOrders.length > 1;

  bool get _isCod =>
      paymentMethod != null &&
      paymentMethod!.toLowerCase() == PaymentMethodType.cod.value;

  bool _isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light;

  /// White rounded shadow card in light mode; the theme card colour in dark mode.
  BoxDecoration _cardDecoration(BuildContext context) {
    final light = _isLight(context);
    return BoxDecoration(
      color: light ? Colors.white : Theme.of(context).cardColor,
      borderRadius: HomeDesign.cardRadius,
      border: light ? Border.all(color: HomeDesign.line) : null,
      boxShadow: light
          ? _kPlacedShadow
          : [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
              ),
            ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final light = _isLight(context);
    return PopScope(
      // Intercept system back so the back gesture/button always returns
      // to the orders tab rather than popping the checkout stack.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _navigateToOrders(context);
      },
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context),
        appBar: AppBar(
          backgroundColor: light
              ? Colors.white
              : Theme.of(context).appBarTheme.backgroundColor,
          foregroundColor: light
              ? HomeDesign.ink
              : Theme.of(context).appBarTheme.foregroundColor,
          surfaceTintColor: light ? Colors.white : null,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: AppLocalizations.of(context)!.back,
            onPressed: () => _navigateToOrders(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.orderPlacedTitle,
            style: light
                ? HomeDesign.headerStrong.copyWith(fontSize: 17)
                : const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            color: light
                ? Colors.transparent
                : Theme.of(context).scaffoldBackgroundColor,
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),
                    _buildSuccessIcon(context),
                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.of(context)!.thankYouForOrder,
                      style: light
                          ? HomeDesign.sectionTitle.copyWith(
                              fontSize: 23,
                              height: 1.2,
                            )
                          : Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isCod
                          ? AppLocalizations.of(context)!.orderPlacedSubtitle
                          : AppLocalizations.of(context)!
                              .orderPlacedOnlineSubtitle,
                      style: light
                          ? HomeDesign.body.copyWith(fontSize: 14)
                          : Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    if (_isMultiOrder) ...[
                      const SizedBox(height: 24),
                      _buildPlacedOrders(context),
                    ] else if (orderNumber != null &&
                        orderNumber!.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _buildOrderNumberCard(context, orderNumber!),
                    ],
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => _navigateToOrders(context),
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: Text(
                          AppLocalizations.of(context)!.viewMyOrders,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: light
                              ? HomeDesign.brandGreen
                              : AppColors.primaryOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: const Icon(Icons.home_rounded),
                        label: Text(
                          AppLocalizations.of(context)!.continueShopping,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              light ? HomeDesign.brandGreen : null,
                          backgroundColor: light ? Colors.white : null,
                          side: light
                              ? BorderSide(
                                  color: HomeDesign.brandGreen,
                                  width: 1.4,
                                )
                              : null,
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToOrders(BuildContext context) {
    // Use goNamed with the named route so the bottom-nav highlights Orders.
    context.go(AppRoutes.orders);
  }

  Widget _buildSuccessIcon(BuildContext context) {
    final light = _isLight(context);
    // Big green check inside two soft halo rings.
    return Container(
      width: 164,
      height: 164,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HomeDesign.brandGreen.withOpacity(light ? 0.08 : 0.14),
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 136,
        height: 136,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: light
              ? HomeDesign.brandGreenSoft
              : HomeDesign.brandGreen.withOpacity(0.22),
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            color: light ? Colors.white : null,
            gradient: light
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [HomeDesign.brandGreen, HomeDesign.brandGreenDark],
                  ),
            shape: BoxShape.circle,
            border: light
                ? Border.all(
                    color: HomeDesign.brandGreen.withOpacity(0.25),
                    width: 1.5,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: HomeDesign.brandGreen.withOpacity(light ? 0.18 : 0.35),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.check_rounded,
            color: light ? HomeDesign.brandGreen : Colors.white,
            size: 58,
          ),
        ),
      ),
    );
  }

  /// One card per order of a multi-shop checkout: order number, shop, items and amount.
  Widget _buildPlacedOrders(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final light = _isLight(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.multiOrderTitle(placedOrders.length),
          style: light
              ? HomeDesign.headerStrong
              : Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.multiOrderSubtitle,
          style: light ? HomeDesign.caption : Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < placedOrders.length; i++)
          _buildPlacedOrderCard(context, placedOrders[i], i + 1),
      ],
    );
  }

  Widget _buildPlacedOrderCard(
    BuildContext context,
    PlacedOrderSummary order,
    int index,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final total = double.tryParse(order.grandTotal ?? '');
    final shop = order.shopName;
    final light = _isLight(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _cardDecoration(context),
      child: InkWell(
        borderRadius: HomeDesign.cardRadius,
        onTap: () => context.push(AppRoutes.orderDetails(order.id.toString())),
        child: Padding(
          padding: const EdgeInsets.all(14),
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
                  size: 19,
                  color: light ? HomeDesign.brandGreen : Colors.green[300],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.orderOfTotal(index, placedOrders.length),
                      style: light
                          ? HomeDesign.caption
                          : Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.orderNumber ?? '#${order.id}',
                      style: light
                          ? HomeDesign.headerStrong.copyWith(
                              fontSize: 15.5,
                              color: HomeDesign.brandGreen,
                            )
                          : Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryOrange,
                              ),
                    ),
                    if (shop != null && shop.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        shop,
                        style: light
                            ? HomeDesign.productName
                            : Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    if (order.itemsCount > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.itemsCount(order.itemsCount),
                        style: light
                            ? HomeDesign.caption
                            : Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (total != null)
                Text(
                  '₹${formatRupees(total)}',
                  style: light
                      ? HomeDesign.price.copyWith(fontSize: 15.5)
                      : Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: light ? HomeDesign.inkMuted : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderNumberCard(BuildContext context, String orderNumber) {
    final light = _isLight(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: light
                  ? HomeDesign.brandGreenSoft
                  : HomeDesign.brandGreen.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 21,
              color: light ? HomeDesign.brandGreen : Colors.green[300],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.orderNumberLabel,
                  style: light
                      ? HomeDesign.caption.copyWith(fontSize: 12.5)
                      : Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  orderNumber,
                  style: light
                      ? HomeDesign.sectionTitle.copyWith(
                          fontSize: 19,
                          color: HomeDesign.brandGreen,
                        )
                      : Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryOrange,
                          ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
