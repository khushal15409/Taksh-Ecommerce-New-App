import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/widgets/guest_auth_wall.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/services/variant_cache_service.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/order.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/order_item.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/order_address.dart';
import 'package:taksh_e_commerce/features/orders/domain/usecases/get_order_details.dart';
import 'package:taksh_e_commerce/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:taksh_e_commerce/features/orders/presentation/cubit/orders_state.dart';
import 'package:taksh_e_commerce/features/reviews/presentation/review_prompt.dart';
import 'package:taksh_e_commerce/features/product/domain/usecases/get_ecommerce_product_details.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Orders page - displays user's orders history
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  /// Light dashboard page colour behind the white cards.
  static const Color _pageBackground = Color(0xFFF4F7F4);

  final ScrollController _ordersScroll = ScrollController();

  /// Loads the next page of orders when the list is scrolled near its end, or
  /// when the loaded orders do not fill the screen yet.
  void _maybeLoadMoreOrders() {
    if (!mounted) return;
    // With no list on screen (every loaded order is hidden by the current
    // filters) there is nothing to scroll, so keep loading pages until a match
    // appears or the pages run out.
    if (_ordersScroll.hasClients) {
      final position = _ordersScroll.position;
      if (position.maxScrollExtent - position.pixels > 300) return;
    }
    context.read<OrdersCubit>().fetchMoreOrders();
  }

  @override
  void dispose() {
    _ordersScroll
      ..removeListener(_maybeLoadMoreOrders)
      ..dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _ordersScroll.addListener(_maybeLoadMoreOrders);
    // Only fetch orders if the user is authenticated
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<OrdersCubit>().fetchOrders();
      // A product that was just delivered: ask for its rating.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ReviewPrompt.maybeShow(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! Authenticated) {
          return const GuestAuthWall(
            redirectToRoute: AppRoutes.orders,
            contentLabel: 'your orders',
            icon: Icons.receipt_long_rounded,
          );
        }
        return _buildOrdersContent(context);
      },
    );
  }

  Widget _buildOrdersContent(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 64,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 19,
                color: HomeDesign.brandGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)!.myOrders,
                    style: HomeDesign.headerStrong.copyWith(fontSize: 17),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Track and manage your orders',
                    style: HomeDesign.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 0,
              child: BlocBuilder<OrdersCubit, OrdersState>(
                builder: (context, state) {
                  if (state is OrdersLoaded) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        borderRadius: BorderRadius.circular(
                          HomeDesign.radiusPill,
                        ),
                      ),
                      child: Text(
                        '${state.orders.total} orders',
                        style: HomeDesign.tileLabel.copyWith(
                          color: HomeDesign.brandGreen,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      body: ColoredBox(
        color: AppBackground.scaffold(context, _pageBackground)!,
        child: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: BlocConsumer<OrdersCubit, OrdersState>(
          listener: (context, state) {
            if (state is OrdersError) {
              AppErrorToast.show(context);
            } else if (state is OrderStatusUpdated) {
              AppToastMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is OrdersLoading) {
              return Center(
                child: CircularProgressIndicator(color: HomeDesign.brandGreen),
              );
            }

            if (state is OrdersLoaded) {
              final orders = state.orders.orders;
              final cubit = context.read<OrdersCubit>();

              if (state.orders.nextPageUrl != null) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _maybeLoadMoreOrders(),
                );
              }

              if (orders.isEmpty &&
                  cubit.currentStatusFilter == null &&
                  cubit.currentDeliveryTypeFilter == null &&
                  cubit.currentDateFilter == null) {
                return _buildEmptyOrders(context);
              }

              return Column(
                children: [
                  // Filter and Sort Controls
                  _buildFilterSortControls(cubit, state.filter),
                  // Orders List
                  Expanded(
                    child: RefreshIndicator(
                      color: HomeDesign.brandGreen,
                      onRefresh: () async {
                        context.read<OrdersCubit>().fetchOrders();
                      },
                      child: orders.isEmpty
                          ? _buildNoResultsFound()
                          : ListView.builder(
                              controller: _ordersScroll,
                              // Keeps pull-to-refresh working on short lists
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
                              itemCount: orders.length,
                              itemBuilder: (context, index) {
                                return _buildOrderCard(context, orders[index]);
                              },
                            ),
                    ),
                  ),
                ],
              );
            }

            // Initial state or error state
            return _buildEmptyOrders(context);
          },
        ),
        ),
      ),
    );
  }

  /// Build filter and sort controls
  Widget _buildFilterSortControls(
    OrdersCubit cubit,
    String? currentFilterState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final deliveryOptions = <Map<String, String?>>[
      {'key': null, 'label': 'All Delivery Types'},
      {'key': 'normal', 'label': l10n.standardDelivery},
      {'key': '30_min', 'label': l10n.quickDelivery},
    ];
    final statusOptions = <Map<String, String?>>[
      {'key': null, 'label': 'All Statuses'},
      {'key': 'ready_for_dispatch', 'label': 'Processing'},
      {'key': 'pending', 'label': 'Pending'},
    ];

    final statusFilterValue = currentFilterState == 'all'
        ? null
        : (currentFilterState ?? cubit.currentStatusFilter);
    final selectedDeliveryType =
        deliveryOptions.any(
          (option) => option['key'] == cubit.currentDeliveryTypeFilter,
        )
        ? cubit.currentDeliveryTypeFilter
        : null;
    final selectedStatus =
        statusOptions.any((option) => option['key'] == statusFilterValue)
        ? statusFilterValue
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String?>(
              initialValue: selectedDeliveryType,
              isExpanded: true,
              style: HomeDesign.tileLabel,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: HomeDesign.brandGreen,
              ),
              borderRadius: HomeDesign.tileRadius,
              dropdownColor: Colors.white,
              decoration: _filterPillDecoration(l10n.deliveryType),
              items: deliveryOptions.map((option) {
                return DropdownMenuItem<String?>(
                  value: option['key'],
                  child: Text(option['label']!),
                );
              }).toList(),
              onChanged: cubit.updateDeliveryTypeFilter,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<String?>(
              initialValue: selectedStatus,
              isExpanded: true,
              style: HomeDesign.tileLabel,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: HomeDesign.brandGreen,
              ),
              borderRadius: HomeDesign.tileRadius,
              dropdownColor: Colors.white,
              decoration: _filterPillDecoration('Delivery Status'),
              items: statusOptions.map((option) {
                return DropdownMenuItem<String?>(
                  value: option['key'],
                  child: Text(option['label']!),
                );
              }).toList(),
              onChanged: cubit.updateStatusFilter,
            ),
          ),
          const SizedBox(width: 8),
          _buildDateFilterChip(cubit),
        ],
      ),
    );
  }

  /// Pill-shaped white field with a hairline border (dashboard filter look).
  InputDecoration _filterPillDecoration(String hintText) {
    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      borderSide: const BorderSide(color: HomeDesign.line),
    );
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      hintText: hintText,
      hintStyle: HomeDesign.caption,
      filled: true,
      fillColor: Colors.white,
      border: pillBorder,
      enabledBorder: pillBorder,
      focusedBorder: pillBorder.copyWith(
        borderSide: BorderSide(color: HomeDesign.brandGreen, width: 1.2),
      ),
    );
  }

  /// Build the calendar date filter chip placed beside the dropdown filters.
  ///
  /// Shows a compact calendar icon when no date is selected and a pill with
  /// the selected date plus a clear button when a date is active.
  Widget _buildDateFilterChip(OrdersCubit cubit) {
    final l10n = AppLocalizations.of(context)!;
    final selectedDate = cubit.currentDateFilter;
    final hasDate = selectedDate != null;

    return Tooltip(
      message: l10n.filterByDate,
      child: GestureDetector(
        onTap: _showDateFilterPicker,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: hasDate ? 12 : 13,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            color: hasDate ? HomeDesign.brandGreen : Colors.white,
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            border: Border.all(
              color: hasDate ? HomeDesign.brandGreen : HomeDesign.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 16,
                color: hasDate ? Colors.white : HomeDesign.brandGreen,
              ),
              if (hasDate) ...[
                const SizedBox(width: 6),
                Text(
                  _formatDateLong(selectedDate),
                  style: HomeDesign.tileLabel.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 2),
                GestureDetector(
                  onTap: () => cubit.updateDateFilter(null),
                  behavior: HitTestBehavior.opaque,
                  child: Tooltip(
                    message: l10n.clearDateFilter,
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Open the Material date picker to choose an order date filter.
  ///
  /// The selectable range is bounded to the last two years up to today so that
  /// users cannot pick future dates (which would always yield no orders).
  Future<void> _showDateFilterPicker() async {
    final cubit = context.read<OrdersCubit>();
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 2, now.month, now.day);

    // Clamp the initial date into the selectable range to satisfy the picker's
    // assertion that firstDate <= initialDate <= lastDate.
    DateTime initialDate = cubit.currentDateFilter ?? now;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(now)) initialDate = now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
      helpText: AppLocalizations.of(context)!.filterByDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: HomeDesign.brandGreen,
              onPrimary: Colors.white,
              onSurface:
                  Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      cubit.updateDateFilter(picked);
    }
  }

  /// Build no results found view
  Widget _buildNoResultsFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStateIcon(Icons.search_off_rounded),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noOrdersFound,
              style: HomeDesign.headerStrong.copyWith(fontSize: 17),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.tryAdjustingFilters,
              style: HomeDesign.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Soft green circle with a green icon, used by the empty states.
  Widget _buildStateIcon(IconData icon) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: HomeDesign.brandGreenSoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 44, color: HomeDesign.brandGreen),
    );
  }

  /// Build empty orders view
  Widget _buildEmptyOrders(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStateIcon(Icons.shopping_bag_outlined),
            const SizedBox(height: 18),
            Text(
              AppLocalizations.of(context)!.noOrdersYet,
              style: HomeDesign.headerStrong.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.yourOrdersAppearHere,
              style: HomeDesign.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: HomeDesign.softShadow,
              ),
              child: ElevatedButton(
                onPressed: () {
                  context.push(AppRoutes.home);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HomeDesign.brandGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 13,
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.startShopping,
                  style: HomeDesign.headerStrong.copyWith(
                    fontSize: 14.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build individual order card
  /// Unpaid online order that has not been cancelled or moved on: the server's order and
  /// payment status decide, the app only reads them.
  bool _canPayNow(Order order) {
    const settled = {'paid', 'success', 'refunded'};
    return order.orderStatus.toLowerCase() == 'pending' &&
        order.paymentMethod.toLowerCase() == 'online' &&
        !settled.contains(order.paymentStatus.toLowerCase());
  }

  /// Lifted "shadow card" look: a strong soft drop shadow plus a faint green
  /// glow, so each order card clearly floats above the page background.
  static const List<BoxShadow> _liftedShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A0E7A32), blurRadius: 6, offset: Offset(0, 1)),
  ];

  Widget _buildOrderCard(BuildContext context, Order order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: _liftedShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: HomeDesign.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            final statusMessage = await context.push<String?>(
              AppRoutes.orderDetails(order.id.toString()),
            );

            if (!mounted || statusMessage == null) {
              return;
            }

            this.context.read<OrdersCubit>().fetchOrders();
            AppToastMessenger.of(this.context).showSnackBar(
              SnackBar(
                content: Text(statusMessage),
                backgroundColor: Colors.green,
              ),
            );
          },
          borderRadius: HomeDesign.cardRadius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order ID, placed date and Statuses
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        size: 19,
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#ORD-${order.orderNumber}',
                            style: HomeDesign.headerStrong.copyWith(
                              fontSize: 15,
                              letterSpacing: 0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 12,
                                color: HomeDesign.inkMuted,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Placed on ${_formatDateLong(order.createdAt)}',
                                  style: HomeDesign.caption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(child: _buildStatusChip(order.orderStatus)),
                          // Payment status chip intentionally hidden for now.
                          // Keep this commented so we can re-enable quickly if
                          // product requirements change.
                          // const SizedBox(width: 4),
                          // Flexible(
                          //   child: _buildPaymentStatusChip(
                          //     order.paymentStatus,
                          //     order.paymentMethod,
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: HomeDesign.line),
              // Body: product preview and delivery address
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Preview Section
                    _OrderProductPreview(
                      order: order,
                      resolveImageUrl: _resolveOrderItemImageUrl,
                    ),
                    // Address Section
                    if (order.address != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAF7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: HomeDesign.line),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: HomeDesign.brandGreenSoft,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: HomeDesign.brandGreen,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Text(
                                  _formatAddress(order.address!),
                                  style: HomeDesign.caption.copyWith(
                                    color: HomeDesign.inkSoft,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Footer: delivery type, order total and actions
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FBF9),
                  border: Border(top: BorderSide(color: HomeDesign.line)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Delivery type and order total
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: order.isExpress
                                  ? HomeDesign.quickTagBg
                                  : HomeDesign.standardTagBg,
                              borderRadius: BorderRadius.circular(
                                HomeDesign.radiusPill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  order.isExpress
                                      ? Icons.flash_on_rounded
                                      : Icons.local_shipping_rounded,
                                  size: 13,
                                  color: order.isExpress
                                      ? HomeDesign.quickTagInk
                                      : HomeDesign.standardTagInk,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _formatDeliveryTypeLabel(context, order),
                                    style: HomeDesign.tag.copyWith(
                                      color: order.isExpress
                                          ? HomeDesign.quickTagInk
                                          : HomeDesign.standardTagInk,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Spacer(),
                        Text(
                          '₹${order.totalAmount}',
                          style: HomeDesign.price.copyWith(
                            fontSize: 18,
                            color: HomeDesign.brandGreenDark,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: HomeDesign.line),
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: HomeDesign.brandGreen,
                          ),
                        ),
                      ],
                    ),
                    // An online order that is still unpaid can be paid (again) from here.
                    if (_canPayNow(order)) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => context.push(
                            AppRoutes.payNowPath(
                              orderId: order.id,
                              orderNumber: order.orderNumber,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: HomeDesign.brandGreen,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: HomeDesign.brandGreen,
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            minimumSize: const Size(0, 46),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            textStyle: HomeDesign.headerStrong.copyWith(
                              fontSize: 14.5,
                            ),
                          ),
                          icon: const Icon(Icons.payment_rounded, size: 18),
                          label: const Text('Pay now'),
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

  String _formatDeliveryTypeLabel(BuildContext context, Order order) {
    final l10n = AppLocalizations.of(context)!;
    if (order.isExpress) {
      return l10n.quickDelivery;
    }

    return l10n.standardDelivery;
  }

  String? _resolveOrderItemImageUrl(String? rawImageUrl) {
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

  /// Build status chip
  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String displayText = status.toUpperCase().replaceAll('_', ' ');

    switch (status.toLowerCase()) {
      case 'ready_for_dispatch':
      case 'processing':
        backgroundColor = const Color(0xFFFFE0B2);
        textColor = const Color(0xFFE65100);
        displayText = 'Processing';
        break;
      case 'dispatched':
        backgroundColor = const Color(0xFFE1F5FE);
        textColor = const Color(0xFF01579B);
        break;
      case 'delivered':
        backgroundColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF2F7A4B);
        break;
      case 'cancelled':
        backgroundColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFB71C1C);
        break;
      default:
        backgroundColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        border: Border.all(color: textColor.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              displayText,
              style: HomeDesign.badge.copyWith(
                color: textColor,
                fontSize: 11,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Build payment status chip
  // ignore: unused_element
  Widget _buildPaymentStatusChip(String status, String method) {
    bool isPaid = status.toLowerCase() == 'paid';
    Color backgroundColor = isPaid
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFFF3E0);
    Color textColor = isPaid
        ? const Color(0xFF2F7A4B)
        : const Color(0xFFEF6C00);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Text(
        status.toUpperCase(),
        style: HomeDesign.badge.copyWith(
          color: textColor,
          fontSize: 10.5,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  /// Format address object to string
  String _formatAddress(OrderAddress address) {
    final parts =
        [
              address.addressLine1,
              if (address.addressLine2 != null &&
                  address.addressLine2!.isNotEmpty)
                address.addressLine2,
              if (address.landmark != null && address.landmark!.isNotEmpty)
                address.landmark,
              address.state?.name,
              address.city?.name,
              address.area?.name,
              address.pincode,
            ]
            .where((part) => part != null && part.toString().trim().isNotEmpty)
            .toList();

    return parts.join(', ');
  }

  /// Format date to long format (e.g. Sep 27, 2025)
  String _formatDateLong(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _OrderProductPreview extends StatefulWidget {
  const _OrderProductPreview({
    required this.order,
    required this.resolveImageUrl,
  });

  final Order order;
  final String? Function(String?) resolveImageUrl;

  @override
  State<_OrderProductPreview> createState() => _OrderProductPreviewState();
}

class _OrderProductPreviewState extends State<_OrderProductPreview> {
  static final Map<int, List<OrderItem>> _orderItemsCache = {};
  static final Map<int, Future<List<OrderItem>>> _pendingOrderItems = {};
  static final Map<int, String?> _productImageCache = {};
  static final Map<int, Future<String?>> _pendingProductImages = {};

  late List<OrderItem> _items;
  final Map<int, String?> _resolvedItemImages = <int, String?>{};

  @override
  void initState() {
    super.initState();
    _initializePreview();
  }

  @override
  void didUpdateWidget(covariant _OrderProductPreview oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.order.id != widget.order.id ||
        oldWidget.order.items != widget.order.items) {
      _initializePreview();
    }
  }

  void _initializePreview() {
    _items = widget.order.items;
    _resolvedItemImages.clear();

    if (_needsRemoteResolution(_items)) {
      _resolveMissingPreviewData();
    }
  }

  bool _needsRemoteResolution(List<OrderItem> items) {
    if (items.isEmpty) {
      return false;
    }

    for (final item in _previewItems(items)) {
      if (_resolvedImageUrl(item) == null) {
        return true;
      }
    }

    return false;
  }

  Iterable<OrderItem> _previewItems(List<OrderItem> items) {
    if (items.length <= 1) {
      return items.take(1);
    }

    return items.take(3);
  }

  String? _resolvedImageUrl(OrderItem item) {
    return widget.resolveImageUrl(_resolvedItemImages[item.id] ?? item.image);
  }

  Future<void> _resolveMissingPreviewData() async {
    final orderId = widget.order.id;
    var resolvedItems = widget.order.items;

    final detailItems = await _fetchOrderItems(orderId);
    if (detailItems.isNotEmpty) {
      resolvedItems = detailItems;
    }

    final resolvedProductImages = await _resolveProductImages(resolvedItems);

    if (!mounted || widget.order.id != orderId) {
      return;
    }

    setState(() {
      _items = resolvedItems;
      _resolvedItemImages
        ..clear()
        ..addAll(resolvedProductImages);
    });
  }

  Future<List<OrderItem>> _fetchOrderItems(int orderId) async {
    if (_orderItemsCache.containsKey(orderId)) {
      return _orderItemsCache[orderId]!;
    }

    final future = _pendingOrderItems.putIfAbsent(orderId, () async {
      final result = await getIt<GetOrderDetails>()(orderId);

      return result.fold((_) => <OrderItem>[], (order) => order.items);
    });

    final items = await future;
    _pendingOrderItems.remove(orderId);
    _orderItemsCache[orderId] = items;
    return items;
  }

  Future<Map<int, String?>> _resolveProductImages(List<OrderItem> items) async {
    final resolvedImages = <int, String?>{};

    for (final item in _previewItems(items)) {
      if (_resolvedImageUrl(item) != null) {
        continue;
      }

      final productId = item.productVariant?.product?.id;
      if (productId == null) {
        continue;
      }

      final productImage = await _fetchProductImage(productId);
      if (productImage != null) {
        resolvedImages[item.id] = productImage;
      }
    }

    return resolvedImages;
  }

  Future<String?> _fetchProductImage(int productId) async {
    if (_productImageCache.containsKey(productId)) {
      return _productImageCache[productId];
    }

    final future = _pendingProductImages.putIfAbsent(productId, () async {
      final result = await getIt<GetEcommerceProductDetails>()(
        GetEcommerceProductDetailsParams(productId: productId),
      );

      return result.fold(
        (_) => null,
        (product) => product.primaryImageUrl?.trim(),
      );
    });

    final imageUrl = await future;
    _pendingProductImages.remove(productId);
    _productImageCache[productId] = imageUrl;
    return imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_items.length == 1) {
      return _buildSingleItemPreview(context, _items.first);
    }

    return _buildMultiItemPreview(context, _items);
  }

  Widget _buildSingleItemPreview(BuildContext context, OrderItem item) {
    final imageUrl = _resolvedImageUrl(item);
    final variantLabel = item.productVariant?.variantLabel ??
        VariantCacheService.instance.getVariantLabel(item.productVariantId);

    return Row(
      children: [
        Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: HomeDesign.tint(0),
            borderRadius: HomeDesign.tileRadius,
            border: Border.all(color: HomeDesign.line),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageUrl != null
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_rounded,
                      color: HomeDesign.inkMuted,
                    ),
                  )
                : const Icon(Icons.image_rounded, color: HomeDesign.inkMuted),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName ??
                    item.productVariant?.product?.name ??
                    'Product',
                style: HomeDesign.productName.copyWith(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (variantLabel != null && variantLabel.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    variantLabel,
                    style: HomeDesign.caption.copyWith(
                      color: HomeDesign.inkSoft,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (item.brandName != null ||
                  item.productVariant?.product != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    item.brandName != null
                        ? 'by ${item.brandName}'
                        : 'Qty: ${item.qty}',
                    style: HomeDesign.caption,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '₹${item.price} × ${item.qty}',
                  style: HomeDesign.tileLabel.copyWith(
                    color: HomeDesign.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMultiItemPreview(BuildContext context, List<OrderItem> items) {
    return Row(
      children: [
        ...items.take(3).toList().asMap().entries.map((entry) {
          final item = entry.value;
          final imageUrl = _resolvedImageUrl(item);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: HomeDesign.tint(entry.key),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: HomeDesign.softShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.image_rounded,
                              size: 20,
                              color: HomeDesign.inkMuted,
                            ),
                      )
                    : const Icon(
                        Icons.image_rounded,
                        size: 20,
                        color: HomeDesign.inkMuted,
                      ),
              ),
            ),
          );
        }),
        if (items.length > 3)
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: HomeDesign.searchBorder),
            ),
            child: Center(
              child: Text(
                '+${items.length - 3}',
                style: HomeDesign.headerStrong.copyWith(
                  fontSize: 14,
                  color: HomeDesign.brandGreen,
                ),
              ),
            ),
          ),
        const SizedBox(width: 12),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: HomeDesign.standardTagBg,
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            ),
            child: Text(
              '${items.length} items',
              style: HomeDesign.tileLabel.copyWith(
                color: HomeDesign.inkSoft,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
