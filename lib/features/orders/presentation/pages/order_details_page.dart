import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/cart/presentation/services/variant_cache_service.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/order.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/order_item.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/refund_transaction.dart';
import 'package:taksh_e_commerce/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:taksh_e_commerce/features/orders/presentation/cubit/orders_state.dart';
import 'package:taksh_e_commerce/features/orders/presentation/pages/return_request_page.dart';
import 'package:taksh_e_commerce/features/product/domain/usecases/get_ecommerce_product_details.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:taksh_e_commerce/core/widgets/app_dialog.dart';

/// Order details page - displays detailed information about a specific order
class OrderDetailsPage extends StatefulWidget {
  final int orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  bool _isCancellingOrder = false;

  /// Cached order details so the page keeps rendering the content even
  /// when the cubit briefly transitions through transient states such as
  /// [DownloadingInvoice] or [OrdersInitial] (e.g. on first build
  /// before [fetchOrderDetails] emits [OrderDetailsLoading]).
  Order? _lastLoadedOrder;

  @override
  void initState() {
    super.initState();
    // Fetch order details when page loads
    context.read<OrdersCubit>().fetchOrderDetails(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: _buildPageHeader(context),
      body: _buildBody(context),
    );
  }

  /// Light green-grey page background behind the white section cards.
  static const Color _pageBackground = Color(0xFFF4F7F4);

  /// White app bar (dashboard style) with the page title and subtitle.
  PreferredSizeWidget _buildPageHeader(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      toolbarHeight: 60,
      leading: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(
          Icons.arrow_back_rounded,
          size: 22,
          color: HomeDesign.ink,
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context)!.orderDetails,
            style: HomeDesign.headerStrong.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 1),
          Text(
            'Track your order & view details',
            style: HomeDesign.caption,
          ),
        ],
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocConsumer<OrdersCubit, OrdersState>(
          listener: (context, state) {
            if (state is OrdersError) {
              if (_isCancellingOrder) {
                setState(() {
                  _isCancellingOrder = false;
                });
              }
              AppErrorToast.show(context, message: state.message);
            } else if (state is OrderDetailsLoaded) {
              // Cache the latest order so the page keeps rendering
              // content while transient states (e.g. DownloadingInvoice)
              // flow through the cubit.
              _lastLoadedOrder = state.order;
            } else if (state is OrderStatusUpdating) {
              AppToastMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Processing update...'),
                  duration: Duration(seconds: 1),
                ),
              );
            } else if (state is OrderStatusUpdated) {
              if (_isCancellingOrder) {
                _isCancellingOrder = false;
                _completeCancelFlow(state.message);
              } else {
                AppToastMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
                context.read<OrdersCubit>().fetchOrderDetails(state.orderId);
              }
            }
          },
          builder: (context, state) {
            if (state is OrderDetailsLoading) {
              return Center(
                child: CircularProgressIndicator(color: HomeDesign.brandGreen),
              );
            }

            if (state is OrderDetailsLoaded) {
              return _buildOrderDetails(context, state.order);
            }

            if (state is OrderStatusUpdating) {
              return Center(
                child: CircularProgressIndicator(color: HomeDesign.brandGreen),
              );
            }

            // While an invoice is being downloaded we keep the order
            // details visible (the progress is shown in a modal
            // dialog). The same applies to the OrdersInitial state
            // and the post-success InvoiceDownloaded state.
            final cached = _lastLoadedOrder;
            if (cached != null &&
                (state is DownloadingInvoice ||
                    state is InvoiceDownloaded ||
                    state is OrdersError ||
                    state is OrdersInitial)) {
              return _buildOrderDetails(context, cached);
            }

            return Center(
              child: Text(AppLocalizations.of(context)!.somethingWentWrong),
            );
          },
    );
  }

  /// Build order details content
  Widget _buildOrderDetails(BuildContext context, Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderHeaderCard(order),
          const SizedBox(height: 12),
          _buildOrderTimelineSection(order),
          const SizedBox(height: 12),
          _buildOrderItemsSection(order),
          const SizedBox(height: 12),
          if (order.address != null) ...[
            _buildDeliveryAddressSection(order),
            const SizedBox(height: 12),
          ],
          _buildPaymentSection(order),
          const SizedBox(height: 12),
          _buildOrderSummarySection(order),
          const SizedBox(height: 12),
          _buildActionButtons(order),
        ],
      ),
    );
  }

  /// Lifted "shadow card" shadow: a strong soft drop plus a faint green glow.
  static const List<BoxShadow> _liftedShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A0E7A32), blurRadius: 6, offset: Offset(0, 1)),
  ];

  /// White rounded card (dashboard card style) shared by every section.
  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: HomeDesign.cardRadius,
    border: Border.all(color: HomeDesign.line),
    boxShadow: _liftedShadow,
  );

  /// White rounded section card with an icon + title header.
  ///
  /// The header shows the icon in a soft green circle (dashboard style);
  /// [iconColor] tints the icon and [filledIcon] is kept for call-site
  /// compatibility.
  Widget _sectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
    Widget? trailing,
    bool filledIcon = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: HomeDesign.headerStrong.copyWith(fontSize: 15.5),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: HomeDesign.line),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  /// Build order header card
  ///
  /// Strong summary card: a green band with the order number, placed date,
  /// status pill and order total, then the estimated delivery and the main
  /// order actions on white.
  Widget _buildOrderHeaderCard(Order order) {
    final l10n = AppLocalizations.of(context)!;
    final canCancel = ![
      'delivered',
      'cancelled',
      'returned',
    ].contains(order.orderStatus.toLowerCase());
    final headerTotal = _parseAmount(order.totalAmount);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEAF6EE), Color(0xFFF7FBF8)],
              ),
              border: Border(
                bottom: BorderSide(
                  color: HomeDesign.brandGreen.withOpacity(0.15),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreen.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: HomeDesign.brandGreen.withOpacity(0.18),
                        ),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: HomeDesign.brandGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.orderNumber(order.orderNumber),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.headerStrong.copyWith(
                              fontSize: 16,
                              color: HomeDesign.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            l10n.placedOn(_formatDateTimeAmPm(order.createdAt)),
                            style: HomeDesign.caption.copyWith(
                              color: HomeDesign.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          HomeDesign.radiusPill,
                        ),
                        border: Border.all(color: HomeDesign.line),
                      ),
                      child: _buildStatusChip(order.orderStatus),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: HomeDesign.brandGreen.withOpacity(0.18),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.totalAmount,
                          style: HomeDesign.tileLabel.copyWith(
                            fontSize: 13,
                            color: HomeDesign.inkSoft,
                          ),
                        ),
                      ),
                      Text(
                        headerTotal != null
                            ? '₹${headerTotal.toStringAsFixed(2)}'
                            : '₹${order.totalAmount}',
                        style: HomeDesign.price.copyWith(
                          fontSize: 20,
                          color: HomeDesign.brandGreenDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (order.estimatedDeliveryTime != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAF7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HomeDesign.line),
                    ),
                    child: _buildInfoRow(
                      Icons.access_time_rounded,
                      l10n.estimatedDelivery,
                      _formatDate(order.estimatedDeliveryTime!),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Row(
                  children: [
                    Expanded(
                      flex: 12,
                      child: OutlinedButton.icon(
                        onPressed: () => _downloadInvoice(order),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text('Download Invoice'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          side: BorderSide(
                            color: HomeDesign.brandGreen,
                            width: 1.4,
                          ),
                          foregroundColor: Colors.white,
                          backgroundColor: HomeDesign.brandGreen,
                          minimumSize: const Size(0, 48),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: HomeDesign.tileLabel.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (canCancel) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 10,
                        child: OutlinedButton.icon(
                          onPressed: () => _cancelOrder(order),
                          icon: const Icon(Icons.cancel_outlined, size: 18),
                          label: Text(l10n.cancelOrder),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            side: const BorderSide(
                              color: HomeDesign.discountRed,
                              width: 1.4,
                            ),
                            foregroundColor: HomeDesign.discountRed,
                            backgroundColor: Colors.white,
                            minimumSize: const Size(0, 48),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: HomeDesign.tileLabel.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Payment card: payment method and status plus the delivery type (moved
  /// here from the header card's info strip).
  Widget _buildPaymentSection(Order order) {
    final l10n = AppLocalizations.of(context)!;
    final isPaid = order.paymentStatus.toLowerCase() == 'paid';
    final statusColor = isPaid ? HomeDesign.brandGreen : HomeDesign.orange;

    Widget infoRow(
      IconData icon,
      String label,
      Widget value,
    ) {
      return Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: HomeDesign.tint(1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: HomeDesign.brandGreen, size: 15),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeDesign.body.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(child: value),
        ],
      );
    }

    Widget valueText(String text, {Color? color}) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: HomeDesign.tileLabel.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: color ?? HomeDesign.ink,
      ),
    );

    return _sectionCard(
      icon: Icons.credit_card_rounded,
      iconColor: HomeDesign.brandGreen,
      title: l10n.paymentMethod,
      child: Column(
        children: [
          infoRow(
            Icons.credit_card_rounded,
            l10n.paymentMethod,
            valueText(order.paymentMethod.toUpperCase()),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
          ),
          infoRow(
            Icons.account_balance_wallet_rounded,
            l10n.paymentStatus,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              ),
              child: Text(
                order.paymentStatus.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HomeDesign.badge.copyWith(
                  color: statusColor,
                  fontSize: 10.5,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
          ),
          infoRow(
            Icons.local_shipping_rounded,
            l10n.deliveryType,
            valueText(
              _formatDeliveryType(context, order.deliveryType, order.isExpress),
            ),
          ),
        ],
      ),
    );
  }

  /// Order tracking timeline (completed steps green, current step emphasised).
  Widget _buildOrderTimelineSection(Order order) {
    final timelineSteps = _buildTimelineSteps(order);
    final currentIndex = timelineSteps.lastIndexWhere(
      (step) => step.isCompleted,
    );

    return _sectionCard(
      icon: Icons.local_shipping_rounded,
      iconColor: HomeDesign.brandGreen,
      filledIcon: true,
      title: 'Order Tracking',
      child: Column(
        children: List.generate(
          timelineSteps.length,
          (index) => _buildTimelineStepTile(
            step: timelineSteps[index],
            isLast: index == timelineSteps.length - 1,
            isCurrent: index == currentIndex,
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineStepTile({
    required _OrderTimelineStep step,
    required bool isLast,
    bool isCurrent = false,
  }) {
    final completedColor = HomeDesign.brandGreen;
    const pendingColor = HomeDesign.line;
    // The line below the current step leads to a pending step, so it stays grey.
    final lineColor =
        step.isCompleted && !isCurrent ? completedColor : pendingColor;

    final Widget indicator;
    if (isCurrent) {
      indicator = Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: completedColor,
          border: Border.all(color: HomeDesign.brandGreenSoft, width: 5),
          boxShadow: [
            BoxShadow(
              color: HomeDesign.brandGreen.withOpacity(0.30),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
      );
    } else if (step.isCompleted) {
      indicator = Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: completedColor,
        ),
        child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
      );
    } else {
      indicator = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: pendingColor, width: 2),
        ),
        child: Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: HomeDesign.inkMuted,
          ),
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                indicator,
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: lineColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  isCurrent ? 12 : 2,
                  isCurrent ? 9 : 2,
                  isCurrent ? 12 : 2,
                  isCurrent ? 10 : 2,
                ),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? HomeDesign.brandGreenSoft
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrent
                        ? HomeDesign.searchBorder
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: HomeDesign.productName.copyWith(
                      fontSize: isCurrent ? 14.5 : 13.5,
                      fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w800,
                      color: isCurrent
                          ? HomeDesign.brandGreenDark
                          : step.isCompleted
                          ? HomeDesign.ink
                          : HomeDesign.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.subtitle,
                    style: HomeDesign.caption.copyWith(
                      color: step.isCompleted
                          ? HomeDesign.inkSoft
                          : HomeDesign.inkMuted,
                    ),
                  ),
                  if (step.timeLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: step.isCompleted
                              ? HomeDesign.brandGreen
                              : HomeDesign.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            step.timeLabel,
                            style: HomeDesign.caption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: step.isCompleted
                                  ? HomeDesign.brandGreen
                                  : HomeDesign.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_OrderTimelineStep> _buildTimelineSteps(Order order) {
    final normalizedStatus = order.orderStatus.toLowerCase();
    final currentRank = _timelineStatusRank(normalizedStatus);

    return [
      _OrderTimelineStep(
        title: 'Order Placed',
        subtitle: 'Your order has been placed successfully',
        timeLabel: _formatTimelineDateTime(order.createdAt),
        isCompleted: currentRank >= 0,
      ),
      _OrderTimelineStep(
        title: 'Order Confirmed',
        subtitle: 'Seller has processed your order',
        timeLabel: _formatTimelineDateTime(order.confirmedAt),
        isCompleted: currentRank >= 1,
      ),
      _OrderTimelineStep(
        title: 'Shipped',
        subtitle: 'Your item has been picked up by the courier',
        timeLabel: _formatTimelineDateTime(_inferShippedTime(order)),
        isCompleted: currentRank >= 2,
      ),
      _OrderTimelineStep(
        title: 'Out for Delivery',
        subtitle: 'Your item is out for delivery',
        timeLabel: _formatTimelineDateTime(_inferOutForDeliveryTime(order)),
        isCompleted: currentRank >= 3,
      ),
      _OrderTimelineStep(
        title: 'Delivered',
        subtitle: 'Your order has been delivered',
        timeLabel: _formatTimelineDateTime(order.deliveredAt),
        isCompleted: currentRank >= 4,
      ),
    ];
  }

  int _timelineStatusRank(String status) {
    switch (status) {
      case 'placed':
      case 'pending':
      case 'new':
        return 0;
      case 'confirmed':
      case 'ready_for_dispatch':
      case 'processing':
        return 1;
      case 'shipped':
      case 'dispatched':
      case 'picked_up':
        return 2;
      case 'out_for_delivery':
        return 3;
      case 'delivered':
        return 4;
      case 'cancelled':
      case 'returned':
        if (status == 'cancelled') {
          return 0;
        }
        return 4;
      default:
        return 0;
    }
  }

  DateTime? _inferShippedTime(Order order) {
    if (_timelineStatusRank(order.orderStatus.toLowerCase()) < 2) {
      return null;
    }

    return order.deliveredAt ??
        order.estimatedDeliveryTime ??
        order.confirmedAt ??
        order.updatedAt;
  }

  DateTime? _inferOutForDeliveryTime(Order order) {
    if (_timelineStatusRank(order.orderStatus.toLowerCase()) < 3) {
      return null;
    }

    return order.deliveredAt ?? order.estimatedDeliveryTime ?? order.updatedAt;
  }

  String _formatTimelineDateTime(DateTime? dateTime) {
    if (dateTime == null) {
      return '';
    }

    return _formatDateTimeWithMonth(dateTime);
  }

  /// Build order items section
  Widget _buildOrderItemsSection(Order order) {
    return _sectionCard(
      icon: Icons.shopping_bag_rounded,
      iconColor: HomeDesign.brandGreen,
      title: AppLocalizations.of(context)!.orderItems(order.items.length),
      child: Column(
        children: order.items
            .map((item) => _buildOrderItemCard(order, item))
            .toList(),
      ),
    );
  }

  /// Build individual order item card
  Widget _buildOrderItemCard(Order order, OrderItem item) {
    final productName =
        item.productName ?? item.productVariant?.product?.name ?? 'Product';
    final sku = item.productVariant?.sku ?? '';
    final variantLabel =
        item.productVariant?.variantLabel ??
        VariantCacheService.instance.getVariantLabel(item.productVariantId) ??
        '';
    final qty = item.qty;
    // `price` already includes the Taksh charge (it is the price the customer
    // saw in the cart), so it is shown as it is.
    final unitPrice = double.tryParse(item.price) ?? 0;
    final totalPrice = unitPrice * qty;
    final canReturn = item.canReturnAt(order.deliveredAt) &&
        order.orderStatus.toLowerCase() == 'delivered';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFB),
        borderRadius: HomeDesign.tileRadius,
        border: Border.all(color: HomeDesign.line),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _OrderItemThumbnail(item: item),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: HomeDesign.productName.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    if (variantLabel.isNotEmpty)
                      Text(
                        variantLabel,
                        style: HomeDesign.caption,
                      )
                    else if (sku.isNotEmpty)
                      Text(
                        'SKU: $sku',
                        style: HomeDesign.caption,
                      ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: HomeDesign.standardTagBg,
                        borderRadius: BorderRadius.circular(
                          HomeDesign.radiusPill,
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(
                          context,
                        )!.qtyPrice(qty, unitPrice.toStringAsFixed(2)),
                        style: HomeDesign.caption.copyWith(
                          color: HomeDesign.inkSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '₹${totalPrice.toStringAsFixed(2)}',
                style: HomeDesign.price.copyWith(
                  fontSize: 16,
                  color: HomeDesign.brandGreenDark,
                ),
              ),
            ],
          ),
          // Return button (only for delivered orders)
          if (canReturn) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showReturnRequest(item),
                icon: const Icon(Icons.keyboard_return_rounded, size: 18),
                label: Text(AppLocalizations.of(context)!.returnItem),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(
                    color: HomeDesign.orange,
                    width: 1.4,
                  ),
                  foregroundColor: HomeDesign.orange,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: HomeDesign.tileLabel.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Build delivery address section
  Widget _buildDeliveryAddressSection(Order order) {
    final address = order.address!;
    final addressLine = [
      address.addressLine1,
      address.addressLine2,
    ].where((line) => line != null && line.trim().isNotEmpty).join(', ');
    final bodyStyle = HomeDesign.body.copyWith(fontSize: 13);

    return _sectionCard(
      icon: Icons.location_on_rounded,
      iconColor: HomeDesign.brandGreen,
      title: AppLocalizations.of(context)!.deliveryAddress,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAF8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HomeDesign.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _addressIcon(Icons.person_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    address.name,
                    style: HomeDesign.productName.copyWith(fontSize: 14.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _addressIcon(Icons.phone_rounded),
                const SizedBox(width: 10),
                Expanded(child: Text(address.mobile, style: bodyStyle)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _addressIcon(Icons.home_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(addressLine, style: bodyStyle),
                      Text(
                        '${address.landmark != null && address.landmark!.isNotEmpty ? '${address.landmark}, ' : ''}${address.pincode}',
                        style: bodyStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Small white circle with a green icon, used by the address rows.
  Widget _addressIcon(IconData icon) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: HomeDesign.line),
      ),
      child: Icon(icon, size: 14, color: HomeDesign.brandGreen),
    );
  }

  /// Build order summary section
  Widget _buildOrderSummarySection(Order order) {
    final l10n = AppLocalizations.of(context)!;
    // `itemsTotal` is the vendor share; the Taksh charge is part of what the
    // customer pays for the product, so it is folded into the subtotal instead
    // of being shown as a separate line.
    final takshCharge = _parseAmount(order.takshChargeTotal) ?? 0;
    final vendorItemsTotal = _parseAmount(order.itemsTotal);
    final itemsTotal = vendorItemsTotal != null
        ? vendorItemsTotal + takshCharge
        : _parseAmount(order.subtotalAmount) ??
              order.items.fold<double>(
                0,
                (sum, item) =>
                    sum + ((double.tryParse(item.price) ?? 0) * item.qty),
              );
    final deliveryCharges = _parseAmount(order.deliveryCharges);
    final platformFee = _parseAmount(order.platformFee);
    final quickDeliveryFee = _parseAmount(order.quickDeliveryFee);
    final discount = _parseAmount(order.discountAmount);
    final totalAmount = _parseAmount(order.totalAmount) ?? itemsTotal;
    final itemCount = order.items.length;

    return _sectionCard(
      icon: Icons.receipt_rounded,
      iconColor: HomeDesign.brandGreen,
      title: l10n.orderSummary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryRow(
            '${l10n.subtotal} ($itemCount ${itemCount == 1 ? 'item' : 'items'})',
            '₹${itemsTotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 6),
          if (order.extraCharges.isNotEmpty) ...[
            // The server's bill: every charge with its own label and amount (delivery charge,
            // platform fee, coupon, anything added later). The total below is the order's
            // own total; nothing is added up again here.
            for (final charge in order.extraCharges) ...[
              const SizedBox(height: 6),
              _buildSummaryRow(
                charge.label,
                '${charge.isDiscount ? '- ' : ''}₹${(_parseAmount(charge.amount) ?? 0).abs().toStringAsFixed(2)}',
                valueColor: charge.isDiscount ? HomeDesign.brandGreen : null,
              ),
            ],
          ] else ...[
            // Older orders / older backend: no `charges`, the fixed fields as before.
          _buildSummaryRow(
            l10n.deliveryCharges,
            deliveryCharges != null && deliveryCharges != 0
                ? '₹${deliveryCharges.toStringAsFixed(2)}'
                : l10n.free,
            valueColor: deliveryCharges != null && deliveryCharges != 0
                ? null
                : HomeDesign.brandGreen,
          ),
          if (platformFee != null && platformFee != 0) ...[
            const SizedBox(height: 6),
            _buildSummaryRow(
              l10n.platformFee,
              '₹${platformFee.toStringAsFixed(2)}',
            ),
          ],
          if (quickDeliveryFee != null && quickDeliveryFee != 0) ...[
            const SizedBox(height: 6),
            _buildSummaryRow(
              l10n.quickDeliveryFee,
              '₹${quickDeliveryFee.toStringAsFixed(2)}',
            ),
          ],
          if (discount != null && discount != 0) ...[
            const SizedBox(height: 6),
            _buildSummaryRow(
              l10n.discountLabel,
              '- ₹${discount.abs().toStringAsFixed(2)}',
              valueColor: HomeDesign.brandGreen,
            ),
          ],
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: HomeDesign.line),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: HomeDesign.searchBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalAmount,
                  style: HomeDesign.headerStrong.copyWith(fontSize: 15),
                ),
                Text(
                  '₹${totalAmount.toStringAsFixed(2)}',
                  style: HomeDesign.price.copyWith(
                    fontSize: 19,
                    color: HomeDesign.brandGreenDark,
                  ),
                ),
              ],
            ),
          ),
          if (order.refundTransactions.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, thickness: 1, color: HomeDesign.line),
            const SizedBox(height: 12),
            Text(
              'Refunds',
              style: HomeDesign.headerStrong.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 2),
            for (final refund in order.refundTransactions)
              _buildRefundRow(refund),
          ],
        ],
      ),
    );
  }

  Widget _buildRefundRow(RefundTransaction refund) {
    final amount = _parseAmount(refund.amount) ?? 0;
    final status = refund.status.replaceAll('_', ' ');

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Wallet credit${status.isEmpty ? '' : ' · $status'}',
              style: HomeDesign.body.copyWith(fontSize: 13.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '+ ₹${amount.toStringAsFixed(2)}',
            style: HomeDesign.tileLabel.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: HomeDesign.brandGreen,
            ),
          ),
        ],
      ),
    );
  }

  double? _parseAmount(String? value) {
    if (value == null) {
      return null;
    }

    final normalized = value.replaceAll(',', '').trim();
    if (normalized.isEmpty) {
      return null;
    }

    return double.tryParse(normalized);
  }

  /// Build action buttons
  Widget _buildActionButtons(Order order) {
    final canReturn = order.canReturn;

    return Column(
      children: [
        if (canReturn)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                _openReturnRequestPage(order: order);
              },
              icon: const Icon(Icons.keyboard_return_rounded, size: 18),
              label: Text(AppLocalizations.of(context)!.returnOrder),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 50),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: BorderSide(color: HomeDesign.orange, width: 1.4),
                foregroundColor: HomeDesign.orange,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: HomeDesign.tileLabel.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        if (canReturn) const SizedBox(height: 12),

        // Need Help Section
        _sectionCard(
          icon: Icons.headset_mic_rounded,
          iconColor: HomeDesign.brandGreen,
          title: AppLocalizations.of(context)!.needHelp,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.orderIssues,
                style: HomeDesign.body.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _openWhatsApp,
                      icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                      label: Text(AppLocalizations.of(context)!.chatWithUs),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: HomeDesign.orange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: const Size(0, 48),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: HomeDesign.tileLabel.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openEmail,
                      icon: const Icon(Icons.mail_outline_rounded, size: 16),
                      label: Text(AppLocalizations.of(context)!.sendEmail),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        side: BorderSide(
                          color: HomeDesign.brandGreen,
                          width: 1.4,
                        ),
                        foregroundColor: HomeDesign.brandGreen,
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: const Size(0, 48),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: HomeDesign.tileLabel.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build info row
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: HomeDesign.brandGreen),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: HomeDesign.body.copyWith(fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: HomeDesign.tileLabel.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: valueColor ?? HomeDesign.ink,
            ),
          ),
        ),
      ],
    );
  }

  /// Build summary row
  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? valueColor,
    bool info = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: HomeDesign.body.copyWith(fontSize: 13.5),
            ),
            if (info) ...[
              const SizedBox(width: 6),
              const Tooltip(
                message: 'Taksh service charge',
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: HomeDesign.inkMuted,
                ),
              ),
            ],
          ],
        ),
        Text(
          value,
          style: HomeDesign.tileLabel.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: valueColor ?? HomeDesign.ink,
          ),
        ),
      ],
    );
  }

  /// Build status chip
  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String displayText;

    switch (status.toLowerCase()) {
      case 'ready_for_dispatch':
        backgroundColor = Colors.orange.withOpacity(0.15);
        textColor = Colors.orange.shade400;
        displayText = AppLocalizations.of(
          context,
        )!.readyForDispatch.toUpperCase();
        break;
      case 'dispatched':
        backgroundColor = Colors.blue.withOpacity(0.15);
        textColor = Colors.blue.shade400;
        displayText = AppLocalizations.of(context)!.dispatched.toUpperCase();
        break;
      case 'delivered':
        backgroundColor = Colors.green.withOpacity(0.15);
        textColor = Colors.green.shade400;
        displayText = AppLocalizations.of(context)!.delivered.toUpperCase();
        break;
      case 'pending':
        backgroundColor = const Color(0xFFDDF3E1);
        textColor = AppColors.secondaryGreen;
        displayText = 'PENDING';
        break;
      default:
        backgroundColor = Theme.of(context).dividerColor.withOpacity(0.1);
        textColor =
            Theme.of(context).textTheme.bodySmall?.color ?? AppColors.grey700;
        displayText = status.toUpperCase().replaceAll('_', ' ');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        border: Border.all(color: textColor.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            displayText,
            style: HomeDesign.badge.copyWith(
              color: textColor,
              fontSize: 10.5,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  /// Format datetime as "2 Oct 2026 at 06:42 AM".
  String _formatDateTimeAmPm(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day} ${months[date.month - 1]} ${date.year} at '
        '${hour12.toString().padLeft(2, '0')}:$minute $suffix';
  }

  /// Format date to readable string
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Format date to DD month YYYY (e.g. 09 March 2026)
  String _formatDateWithMonth(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];

    return '$day $month ${date.year}';
  }

  /// Format datetime to DD month YYYY at HH:mm (e.g. 09 March 2026 at 20:08)
  String _formatDateTimeWithMonth(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${_formatDateWithMonth(date)} at $hour:$minute';
  }

  /// Format delivery type
  String _formatDeliveryType(
    BuildContext context,
    String type,
    bool isExpress,
  ) {
    final l10n = AppLocalizations.of(context)!;
    // No guaranteed time exists for Quick delivery: label only.
    if (isExpress) {
      return l10n.quickDelivery;
    }
    switch (type.toLowerCase()) {
      case 'normal':
      case '1_day':
        return 'Normal Delivery';
      default:
        return type.toUpperCase();
    }
  }

  /// Show return request bottom sheet for specific item
  Future<void> _showReturnRequest(OrderItem item) async {
    final didSubmit = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<OrdersCubit>(),
          child: ReturnRequestPage(
            orderId: widget.orderId,
            items: [item],
            initialSelectedItem: item,
          ),
        ),
      ),
    );

    if (didSubmit == true && mounted) {
      context.read<OrdersCubit>().fetchOrderDetails(widget.orderId);
    }
  }

  /// Open return request page for full order flow.
  Future<void> _openReturnRequestPage({required Order order}) async {
    final didSubmit = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<OrdersCubit>(),
          child: ReturnRequestPage(orderId: order.id, items: order.returnableItems),
        ),
      ),
    );

    if (didSubmit == true && mounted) {
      context.read<OrdersCubit>().fetchOrderDetails(order.id);
    }
  }

  /// Download the invoice PDF for the given order.
  ///
  /// Shows a modal progress dialog while the file is being downloaded
  /// and opens the PDF with the system viewer once the download
  /// completes. On failure, the error is surfaced through the existing
  /// OrdersError toast.
  Future<void> _downloadInvoice(Order order) async {
    if (order.orderNumber.isEmpty) {
      AppToastMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice is not available for this order.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Capture the cubit from the page's context BEFORE showing the
    // dialog. The dialog is rendered in a separate Navigator overlay
    // that does not inherit the BlocProvider from the page, so we
    // re-provide it inside the dialog via BlocProvider.value.
    final cubit = context.read<OrdersCubit>();
    _showInvoiceDownloadDialog(context, cubit, order.orderNumber);

    await cubit.downloadInvoice(order.orderNumber);
  }

  void _showInvoiceDownloadDialog(
    BuildContext context,
    OrdersCubit cubit,
    String orderNumber,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocProvider<OrdersCubit>.value(
          value: cubit,
          child: BlocConsumer<OrdersCubit, OrdersState>(
            listenWhen: (previous, current) =>
                current is DownloadingInvoice ||
                current is InvoiceDownloaded ||
                current is OrdersError,
            listener: (dialogContext, state) {
              if (state is InvoiceDownloaded &&
                  state.orderNumber == orderNumber) {
                Navigator.of(dialogContext).pop();
                _onInvoiceDownloaded(context, state);
              } else if (state is OrdersError) {
                Navigator.of(dialogContext).pop();
              }
            },
            buildWhen: (previous, current) => current is DownloadingInvoice,
            builder: (dialogContext, state) {
              final progress = state is DownloadingInvoice
                  ? state.progress.clamp(0.0, 1.0)
                  : 0.0;
              return PopScope(
                canPop: false,
                child: AppAlertDialog(
                  iconData: Icons.receipt_long_rounded,
                  title: const Text('Downloading invoice'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Order #$orderNumber',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: HomeDesign.brandGreenSoft,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            HomeDesign.brandGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: HomeDesign.brandGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _onInvoiceDownloaded(BuildContext context, InvoiceDownloaded state) {
    AppToastMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invoice for order #${state.orderNumber} downloaded successfully',
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'OPEN',
          textColor: Colors.white,
          onPressed: () => _openInvoiceFile(context, state.filePath),
        ),
      ),
    );
  }

  Future<void> _openInvoiceFile(
    BuildContext context,
    String filePath,
  ) async {
    try {
      final result = await OpenFilex.open(filePath);
      if (result.type != ResultType.done && context.mounted) {
        AppToastMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open invoice (${result.message}). '
              'File saved at: $filePath',
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppToastMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open invoice. File saved at: $filePath',
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Mock function to cancel order (simulates API call)
  Future<void> _cancelOrder(Order order) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AppAlertDialog(
        tone: AppDialogTone.danger,
        iconData: Icons.cancel_outlined,
        title: Text(AppLocalizations.of(context)!.cancelOrder),
        content: Text(
          'Are you sure you want to cancel order #${order.orderNumber}?', // Keep number formatted
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.exit, // Or 'Yes, Cancel'
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _isCancellingOrder = true;
      });
      context.read<OrdersCubit>().cancelOrder(order.id);
    }
  }

  void _completeCancelFlow(String message) {
    if (!mounted) {
      return;
    }

    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop<String>(message);
      return;
    }

    AppToastMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
    context.go(AppRoutes.orders);
  }

  /// Open WhatsApp chat
  Future<void> _openWhatsApp() async {
    final whatsappUrl = Uri.parse(
      'https://wa.me/${SupportContacts.whatsappNumber}?text=Hi, I need help with my order',
    );

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        AppErrorToast.show(context);
      }
    }
  }

  /// Open email client
  Future<void> _openEmail() async {
    final emailUrl = Uri.parse(
      'mailto:${SupportContacts.email}?subject=Order Support Request&body=Hi, I need help with my order',
    );

    if (await canLaunchUrl(emailUrl)) {
      await launchUrl(emailUrl);
    } else {
      if (mounted) {
        AppErrorToast.show(context);
      }
    }
  }
}

class _OrderItemThumbnail extends StatefulWidget {
  const _OrderItemThumbnail({required this.item});

  final OrderItem item;

  @override
  State<_OrderItemThumbnail> createState() => _OrderItemThumbnailState();
}

class _OrderItemThumbnailState extends State<_OrderItemThumbnail> {
  static final Map<int, String?> _productImageCache = <int, String?>{};
  static final Map<int, Future<String?>> _pendingProductImages =
      <int, Future<String?>>{};

  String? _resolvedImageUrl;

  @override
  void initState() {
    super.initState();
    _initializeImage();
  }

  @override
  void didUpdateWidget(covariant _OrderItemThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.item.id != widget.item.id ||
        oldWidget.item.image != widget.item.image ||
        oldWidget.item.productVariant?.product?.id !=
            widget.item.productVariant?.product?.id ||
        oldWidget.item.productVariant?.productId !=
            widget.item.productVariant?.productId) {
      _initializeImage();
    }
  }

  void _initializeImage() {
    _resolvedImageUrl = _normalizeImageUrl(widget.item.image);
    if (_resolvedImageUrl != null) {
      return;
    }

    final productId =
        widget.item.productVariant?.product?.id ??
        widget.item.productVariant?.productId;
    if (productId == null) {
      return;
    }

    if (_productImageCache.containsKey(productId)) {
      _resolvedImageUrl = _normalizeImageUrl(_productImageCache[productId]);
      return;
    }

    _resolveMissingImage(productId);
  }

  Future<void> _resolveMissingImage(int productId) async {
    final future = _pendingProductImages.putIfAbsent(productId, () async {
      final result = await getIt<GetEcommerceProductDetails>()(
        GetEcommerceProductDetailsParams(productId: productId),
      );

      return result.fold(
        (_) => null,
        (product) => _normalizeImageUrl(product.primaryImageUrl),
      );
    });

    final imageUrl = await future;
    _pendingProductImages.remove(productId);
    _productImageCache[productId] = imageUrl;

    if (!mounted) {
      return;
    }

    setState(() {
      _resolvedImageUrl = imageUrl;
    });
  }

  String? _normalizeImageUrl(String? rawImageUrl) {
    final normalized = rawImageUrl?.trim();
    if (normalized == null ||
        normalized.isEmpty ||
        normalized.toLowerCase() == 'null') {
      return null;
    }

    final imageUri = Uri.tryParse(normalized);
    if (imageUri != null && imageUri.hasScheme) {
      return normalized;
    }

    final apiBaseUri = Uri.parse(ApiConstants.activeBaseUrl);
    final originUri = apiBaseUri.replace(path: '', query: '', fragment: '');
    final origin = originUri.toString().replaceAll(RegExp(r'/$'), '');

    if (normalized.startsWith('/')) {
      return '$origin$normalized';
    }

    return '$origin/$normalized';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: HomeDesign.tint(widget.item.id),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HomeDesign.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _resolvedImageUrl != null
            ? Image.network(
                _resolvedImageUrl!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.shopping_bag_rounded,
                  color: HomeDesign.inkMuted,
                  size: 22,
                ),
              )
            : const Icon(
                Icons.shopping_bag_rounded,
                color: HomeDesign.inkMuted,
                size: 26,
              ),
      ),
    );
  }
}

class _OrderTimelineStep {
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isCompleted;

  const _OrderTimelineStep({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.isCompleted,
  });
}
