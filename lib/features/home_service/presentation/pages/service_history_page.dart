import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/app_spacing.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/service_booking.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_cubit.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_state.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/utils/service_invoice_downloader.dart';
import 'package:url_launcher/url_launcher.dart';

/// Page displaying service booking history with rich detail view.
///
/// Backed by the marketplace endpoints `GET /service/book` (list) and
/// `GET /service/book/{id}` (detail).
class ServiceHistoryPage extends StatelessWidget {
  final int? serviceId;

  const ServiceHistoryPage({super.key, this.serviceId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<HomeServiceCubit>()..fetchServiceBookings(perPage: 15),
      child: _ServiceHistoryBody(serviceId: serviceId),
    );
  }
}

// ─── Helpers ───────────────────────────────────────────────────────────────

final _dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

const _pageBg = Color(0xFFF4F7F4);
const _softFill = Color(0xFFF7FAF7);

/// White rounded shadow card of the dashboard theme.
const _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: HomeDesign.cardRadius,
  border: Border.fromBorderSide(BorderSide(color: HomeDesign.line)),
  boxShadow: [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ],
);

/// White app bar of the dashboard theme.
PreferredSizeWidget _whiteAppBar(Widget title, {List<Widget>? actions}) {
  return AppBar(
    title: DefaultTextStyle.merge(
      style: HomeDesign.headerStrong.copyWith(fontSize: 17),
      child: title,
    ),
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.white,
    foregroundColor: HomeDesign.ink,
    iconTheme: const IconThemeData(color: HomeDesign.ink),
    elevation: 0,
    scrolledUnderElevation: 0,
    shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
    actions: actions,
  );
}

String _formatDate(DateTime? date) =>
    date != null ? _dateFormat.format(date) : '—';

String _formatAmount(double amount) {
  if (amount == amount.roundToDouble()) {
    return amount.toStringAsFixed(0);
  }
  return amount.toStringAsFixed(2);
}

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'completed':
    case 'paid':
      return HomeDesign.brandGreen;
    case 'pending':
      return const Color(0xFFF57F17);
    case 'confirmed':
    case 'accepted':
    case 'assigned':
    case 'provider_assigned':
      return const Color(0xFF1565C0);
    case 'cancelled':
      return const Color(0xFFC62828);
    case 'in_progress':
    case 'in-progress':
    case 'started':
      return const Color(0xFF6A1B9A);
    default:
      return const Color(0xFF616161);
  }
}

/// The booking list/detail APIs return the service name, not its slug, so a
/// best-effort slug is derived for consistent theming.
String _serviceSlugFromName(String name) {
  final normalized = name.toLowerCase();
  if (normalized.contains('courier')) return 'courier-booking';
  if (normalized.contains('electric')) return 'electrician';
  if (normalized.contains('plumb')) return 'plumber';
  if (normalized.contains('salon') ||
      normalized.contains('parlor') ||
      normalized.contains('parlour')) {
    return 'salon-parlor';
  }
  return '';
}

List<Color> _serviceGradient(String slug) {
  switch (slug) {
    case 'courier-booking':
      return [const Color(0xFFF97316), const Color(0xFFF97316)];
    case 'electrician':
      return [const Color(0xFF1976D2), const Color(0xFF42A5F5)];
    case 'plumber':
      return [const Color(0xFF2F7A4B), const Color(0xFF66BB6A)];
    case 'salon-parlor':
      return [const Color(0xFFC2185B), const Color(0xFFEC407A)];
    default:
      return [const Color(0xFF5E35B1), const Color(0xFF7E57C2)];
  }
}

IconData _serviceIcon(String slug) {
  switch (slug) {
    case 'courier-booking':
      return Icons.local_shipping_rounded;
    case 'electrician':
      return Icons.electrical_services_rounded;
    case 'plumber':
      return Icons.plumbing_rounded;
    case 'salon-parlor':
      return Icons.content_cut_rounded;
    default:
      return Icons.home_repair_service_rounded;
  }
}

bool _isPaid(ServiceBooking booking) =>
    booking.paymentStatus.toLowerCase() == 'paid';

void _downloadInvoice(BuildContext context, ServiceBooking booking) {
  downloadServiceInvoice(
    context,
    path: ApiConstants.serviceBookInvoice(booking.id),
    bookingNumber: booking.bookingNumber,
  );
}

bool _canCancel(ServiceBooking booking) {
  if (booking.isCancelled) return false;
  final status = booking.status.toLowerCase();
  return status != 'completed' && status != 'cancelled';
}

/// Shows a confirmation dialog with an optional cancellation reason and
/// dispatches the cancel request on confirm.
Future<void> _confirmCancel(
  BuildContext context,
  HomeServiceCubit cubit,
  int bookingId,
) async {
  final reasonController = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        'Cancel Booking?',
        style: HomeDesign.headerStrong.copyWith(fontSize: 18),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This will cancel your service booking. This action cannot be '
            'undone.',
            style: HomeDesign.body,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: reasonController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Reason (optional)',
              hintText: 'Tell us why you are cancelling',
              hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: HomeDesign.searchBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: HomeDesign.searchBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: HomeDesign.brandGreen,
                  width: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          style: TextButton.styleFrom(
            foregroundColor: HomeDesign.inkSoft,
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
          child: const Text('Keep Booking'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: HomeDesign.discountRed,
            foregroundColor: Colors.white,
            elevation: 0,
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Cancel Booking'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    final reason = reasonController.text.trim();
    cubit.cancelServiceBooking(
      bookingId: bookingId,
      reason: reason.isEmpty ? null : reason,
    );
  }

  reasonController.dispose();
}

// ─── Main Body ─────────────────────────────────────────────────────────────

class _ServiceHistoryBody extends StatelessWidget {
  final int? serviceId;

  const _ServiceHistoryBody({this.serviceId});

  List<ServiceBooking> _filter(List<ServiceBooking> bookings) {
    if (serviceId == null) return bookings;
    return bookings.where((b) => b.serviceId == serviceId).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: _whiteAppBar(
        const Text('Service History'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: HomeDesign.brandGreen,
                backgroundColor: HomeDesign.brandGreenSoft,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                size: 18,
                color: HomeDesign.brandGreen,
              ),
              label: const Text(
                'New Booking',
                style: TextStyle(
                  color: HomeDesign.brandGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocListener<HomeServiceCubit, HomeServiceState>(
        listener: (context, state) {
          if (state is ServiceBookingCancelled) {
            AppToastMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Booking cancelled successfully'),
                backgroundColor: HomeDesign.brandGreen,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<HomeServiceCubit>().fetchServiceBookings(perPage: 15);
          } else if (state is ServiceBookingCancelError) {
            AppToastMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: BlocBuilder<HomeServiceCubit, HomeServiceState>(
          builder: (context, state) {
            if (state is ServiceBookingsLoading ||
                state is ServiceBookingCancelling) {
              return _buildLoadingView();
            }
            if (state is ServiceBookingsError) {
              return _ErrorView(
                message: state.message,
                onRetry: () => context
                    .read<HomeServiceCubit>()
                    .fetchServiceBookings(perPage: 15),
              );
            }
            if (state is ServiceBookingsLoaded) {
              final bookings = _filter(state.page.bookings);
              if (bookings.isEmpty) {
                return const _EmptyView();
              }
              return RefreshIndicator(
                onRefresh: () => context
                    .read<HomeServiceCubit>()
                    .fetchServiceBookings(perPage: 15),
                color: HomeDesign.brandGreen,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                  itemCount: bookings.length + 1, // +1 for header
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildHistoryHeader(context, bookings.length);
                    }
                    final booking = bookings[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BookingCard(
                        booking: booking,
                        onTap: () => _openOrderDetails(context, booking),
                        onCancel: () => _confirmCancel(
                          context,
                          context.read<HomeServiceCubit>(),
                          booking.id,
                        ),
                      ),
                    );
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _openOrderDetails(BuildContext context, ServiceBooking booking) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => _BookingDetailPage(bookingId: booking.id),
          ),
        )
        .then((_) {
          if (context.mounted) {
            context.read<HomeServiceCubit>().fetchServiceBookings(perPage: 15);
          }
        });
  }

  Widget _buildHistoryHeader(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 2),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: HomeDesign.brandGreen,
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              boxShadow: [
                BoxShadow(
                  color: HomeDesign.brandGreen.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  count == 1 ? 'Booking' : 'Bookings',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        children: List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 140,
              decoration: _cardDecoration,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: HomeDesign.brandGreenSoft,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 120,
                              height: 14,
                              decoration: BoxDecoration(
                                color: HomeDesign.line,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: 80,
                              height: 12,
                              decoration: BoxDecoration(
                                color: HomeDesign.line,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 60,
                        height: 24,
                        decoration: BoxDecoration(
                          color: HomeDesign.line,
                          borderRadius: BorderRadius.circular(
                            HomeDesign.radiusPill,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: HomeDesign.line,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: HomeDesign.line,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Booking Card ──────────────────────────────────────────────────────────

class _BookingCard extends StatelessWidget {
  final ServiceBooking booking;
  final VoidCallback onTap;
  final VoidCallback onCancel;

  const _BookingCard({
    required this.booking,
    required this.onTap,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final slug = _serviceSlugFromName(booking.serviceName);
    final grad = _serviceGradient(slug);
    final sColor = _statusColor(booking.status);
    final showCancel = _canCancel(booking);

    return Container(
      decoration: _cardDecoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: HomeDesign.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top row: icon + name + status ──
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: grad.first.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _serviceIcon(slug),
                        color: grad.first,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.serviceName.isNotEmpty
                                ? booking.serviceName
                                : 'Service Booking',
                            style: HomeDesign.headerStrong.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Booking #${booking.bookingNumber}',
                            style: HomeDesign.caption.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(
                      label: booking.status.toUpperCase().replaceAll('_', ' '),
                      color: sColor,
                      small: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, thickness: 1, color: HomeDesign.line),
                const SizedBox(height: 12),

                // ── Dates row ──
                Row(
                  children: [
                    Expanded(
                      child: _DateInfo(
                        label: 'Booked on',
                        value: _formatDate(booking.createdAt),
                        icon: Icons.calendar_today_rounded,
                      ),
                    ),
                    Container(width: 1, height: 30, color: HomeDesign.line),
                    Expanded(
                      child: _DateInfo(
                        label: booking.providerName != null
                            ? 'Provider'
                            : 'Payment',
                        value:
                            booking.providerName ??
                            booking.paymentStatus.toUpperCase(),
                        icon: booking.providerName != null
                            ? Icons.engineering_rounded
                            : Icons.account_balance_wallet_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Amount ──
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _softFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Service Charge',
                        style: HomeDesign.body.copyWith(fontSize: 13),
                      ),
                      Text(
                        '₹${_formatAmount(booking.serviceCharge)}',
                        style: HomeDesign.price.copyWith(
                          fontSize: 16,
                          color: HomeDesign.brandGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Cancel + Download Invoice ──
                Row(
                  children: [
                    if (showCancel) ...[
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: onCancel,
                            icon: const Icon(
                              Icons.cancel_rounded,
                              size: 16,
                              color: HomeDesign.discountRed,
                            ),
                            label: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: HomeDesign.discountRed,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: HomeDesign.discountRed.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    if (_isPaid(booking))
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: () => _downloadInvoice(context, booking),
                            icon: const Icon(
                              Icons.download_rounded,
                              size: 16,
                              color: HomeDesign.brandGreen,
                            ),
                            label: const Text(
                              'Invoice',
                              style: TextStyle(
                                color: HomeDesign.brandGreen,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: HomeDesign.brandGreen,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft tinted status pill.
class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool small;

  const _StatusPill({
    required this.label,
    required this.color,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 12,
        vertical: small ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: small ? 10 : 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }
}

class _DateInfo extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DateInfo({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: HomeDesign.brandGreen),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: HomeDesign.caption.copyWith(fontSize: 10.5)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: HomeDesign.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Booking Detail Page ───────────────────────────────────────────────────

class _BookingDetailPage extends StatelessWidget {
  final int bookingId;

  const _BookingDetailPage({required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<HomeServiceCubit>()..fetchServiceBookingDetail(bookingId),
      child: _BookingDetailBody(bookingId: bookingId),
    );
  }
}

class _BookingDetailBody extends StatelessWidget {
  final int bookingId;

  const _BookingDetailBody({required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeServiceCubit, HomeServiceState>(
      listener: (context, state) {
        if (state is ServiceBookingCancelled) {
          AppToastMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking cancelled successfully'),
              backgroundColor: HomeDesign.brandGreen,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<HomeServiceCubit>().fetchServiceBookingDetail(bookingId);
        } else if (state is ServiceBookingCancelError) {
          AppToastMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: BlocBuilder<HomeServiceCubit, HomeServiceState>(
        builder: (context, state) {
          if (state is ServiceBookingDetailLoaded) {
            return _buildDetail(context, state.booking);
          }
          return Scaffold(
            backgroundColor: _pageBg,
            appBar: _whiteAppBar(const Text('Booking Details')),
            body: state is ServiceBookingDetailError
                ? _ErrorView(
                    message: state.message,
                    onRetry: () => context
                        .read<HomeServiceCubit>()
                        .fetchServiceBookingDetail(bookingId),
                  )
                : const Center(
                    child: CircularProgressIndicator(
                      color: HomeDesign.brandGreen,
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, ServiceBooking booking) {
    final slug = _serviceSlugFromName(booking.serviceName);
    final grad = _serviceGradient(slug);
    final sColor = _statusColor(booking.status);
    final showCancel = _canCancel(booking);

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: _whiteAppBar(Text('Booking #${booking.bookingNumber}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        children: [

          // ── Service + Status header ──
          _SectionCard(
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: grad.first.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _serviceIcon(slug),
                    color: grad.first,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceName.isNotEmpty
                            ? booking.serviceName
                            : 'Service Booking',
                        style: HomeDesign.headerStrong.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Booking #${booking.bookingNumber}',
                        style: HomeDesign.caption.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                _StatusPill(
                  label: booking.status.toUpperCase().replaceAll('_', ' '),
                  color: sColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Customer Details ──
          if (booking.customerName != null || booking.customerMobile != null)
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(
                    icon: Icons.person_rounded,
                    title: 'Customer Details',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(label: 'Name', value: booking.customerName ?? '—'),
                  _DetailRow(
                    label: 'Mobile',
                    value: booking.customerMobile ?? '—',
                  ),
                ],
              ),
            ),
          if (booking.customerName != null || booking.customerMobile != null)
            const SizedBox(height: 12),

          // ── Address Details ──
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  icon: Icons.location_on_rounded,
                  title: 'Address Details',
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailRow(
                  label: 'Full Address',
                  value: _buildAddress(booking),
                ),
                if (booking.landmark != null && booking.landmark!.isNotEmpty)
                  _DetailRow(label: 'Landmark', value: booking.landmark!),
                _DetailRow(label: 'Pincode', value: booking.pincode),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Service Description ──
          if (booking.serviceShortDescription != null &&
              booking.serviceShortDescription!.isNotEmpty)
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(
                    icon: Icons.description_rounded,
                    title: 'Service',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    booking.serviceShortDescription!,
                    style: HomeDesign.body.copyWith(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          if (booking.serviceShortDescription != null &&
              booking.serviceShortDescription!.isNotEmpty)
            const SizedBox(height: 12),

          // ── Provider ──
          if (booking.providerName != null)
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(
                    icon: Icons.engineering_rounded,
                    title: 'Service Provider',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _DetailRow(label: 'Name', value: booking.providerName!),
                  if (booking.providerStatus != null)
                    _DetailRow(
                      label: 'Status',
                      value: booking.providerStatus!.toUpperCase().replaceAll(
                        '_',
                        ' ',
                      ),
                    ),
                ],
              ),
            ),
          if (booking.providerName != null)
            const SizedBox(height: 12),

          // ── Payment Information ──
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  icon: Icons.payment_rounded,
                  title: 'Payment Information',
                ),
                const SizedBox(height: AppSpacing.sm),
                _PriceRow(
                  label: 'Service Charge',
                  amount: booking.serviceCharge,
                ),
                _PriceRow(
                  label: 'Paid Amount',
                  amount: booking.effectivePaidAmount,
                ),
                if (booking.refundAmount > 0)
                  _PriceRow(
                    label: 'Refund Amount',
                    amount: booking.refundAmount,
                    isDiscount: true,
                  ),
                const Divider(height: 20),
                _PriceRow(
                  label: 'Total',
                  amount: booking.serviceCharge,
                  isBold: true,
                  color: HomeDesign.brandGreen,
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _softFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Payment Status',
                        style: HomeDesign.body.copyWith(fontSize: 13),
                      ),
                      _StatusPill(
                        label: booking.paymentStatus.toUpperCase(),
                        color: _statusColor(booking.paymentStatus),
                        small: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Timeline ──
          if (booking.timeline.isNotEmpty)
            _SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle(
                    icon: Icons.timeline_rounded,
                    title: 'Timeline',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...booking.timeline.map(
                    (entry) => _TimelineRow(
                      entry: entry,
                      color: HomeDesign.brandGreen,
                    ),
                  ),
                ],
              ),
            ),
          if (booking.timeline.isNotEmpty)
            const SizedBox(height: 12),

          // ── Cancel + Download Invoice ──
          Row(
            children: [
              if (showCancel) ...[
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmCancel(
                        context,
                        context.read<HomeServiceCubit>(),
                        booking.id,
                      ),
                      icon: const Icon(
                        Icons.cancel_rounded,
                        size: 18,
                        color: HomeDesign.discountRed,
                      ),
                      label: const Text(
                        'Cancel Booking',
                        style: TextStyle(
                          color: HomeDesign.discountRed,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: HomeDesign.discountRed.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              if (_isPaid(booking))
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _downloadInvoice(context, booking),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text(
                        'Download Invoice',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeDesign.brandGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Need Help ──
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  icon: Icons.help_outline_rounded,
                  title: 'Need Help?',
                ),
                const SizedBox(height: 8),
                Text(
                  'Do you have any issues with this booking?',
                  style: HomeDesign.body.copyWith(fontSize: 13),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => _openWhatsApp(booking.bookingNumber),
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 18,
                    ),
                    label: const Text('Chat with us'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _openEmail(booking.bookingNumber),
                    icon: const Icon(Icons.email_rounded, size: 18),
                    label: const Text('Send us an email'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: HomeDesign.brandGreen),
                      foregroundColor: HomeDesign.brandGreen,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Implement callback request
                    },
                    icon: const Icon(
                      Icons.phone_callback_rounded,
                      size: 18,
                      color: HomeDesign.brandGreen,
                    ),
                    label: const Text(
                      'Call me back',
                      style: TextStyle(color: HomeDesign.brandGreen),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: HomeDesign.brandGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _buildAddress(ServiceBooking booking) {
    final parts = <String>[
      if (booking.addressLine != null && booking.addressLine!.isNotEmpty)
        booking.addressLine!,
      if (booking.addressLine2 != null && booking.addressLine2!.isNotEmpty)
        booking.addressLine2!,
      if (booking.city != null && booking.city!.isNotEmpty) booking.city!,
      if (booking.state != null && booking.state!.isNotEmpty) booking.state!,
    ];
    return parts.isEmpty ? '—' : parts.join(', ');
  }

  Future<void> _openWhatsApp(String bookingNumber) async {
    final whatsappUrl = SupportContacts.whatsappUri();
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openEmail(String bookingNumber) async {
    final emailUrl = SupportContacts.mailtoUri(
      subject: 'Service Booking Support',
      body: 'Hi, I need help with my service booking #$bookingNumber',
    );
    if (await canLaunchUrl(emailUrl)) {
      await launchUrl(emailUrl);
    }
  }
}

// ─── Reusable Widgets ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: HomeDesign.brandGreen, size: 17),
        ),
        const SizedBox(width: 10),
        Text(title, style: HomeDesign.headerStrong.copyWith(fontSize: 15)),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: HomeDesign.caption.copyWith(fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: HomeDesign.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isBold;
  final bool isDiscount;
  final Color? color;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isBold = false,
    this.isDiscount = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final displayAmount = isDiscount
        ? '- ₹${amount.abs().toStringAsFixed(2)}'
        : '₹${amount.toStringAsFixed(2)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isBold ? HomeDesign.ink : HomeDesign.inkSoft,
              fontSize: isBold ? 14.5 : 13,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
          Text(
            displayAmount,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              fontSize: isBold ? 17 : 13,
              color: isDiscount
                  ? HomeDesign.brandGreen
                  : (color ?? HomeDesign.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final ServiceBookingTimelineEntry entry;
  final Color color;

  const _TimelineRow({required this.entry, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HomeDesign.brandGreenSoft,
                    width: 2,
                  ),
                ),
              ),
              Container(width: 2, height: 22, color: HomeDesign.line),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title.isNotEmpty ? entry.title : entry.status,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: HomeDesign.ink,
                  ),
                ),
                if (entry.at != null)
                  Text(
                    _formatDate(entry.at),
                    style: HomeDesign.caption.copyWith(fontSize: 11),
                  ),
                if (entry.reason != null && entry.reason!.isNotEmpty)
                  Text(
                    entry.reason!,
                    style: HomeDesign.body.copyWith(fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty View ────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.history_rounded,
                size: 42,
                color: HomeDesign.brandGreen,
              ),
            ),
            const SizedBox(height: 20),
            Text('No previous bookings', style: HomeDesign.headerStrong),
            const SizedBox(height: 6),
            Text(
              'Your service booking history\nwill appear here',
              style: HomeDesign.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Error View ────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: HomeDesign.discountRed.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 36,
                color: HomeDesign.discountRed,
              ),
            ),
            const SizedBox(height: 16),
            Text('Could not load history', style: HomeDesign.headerStrong),
            const SizedBox(height: 6),
            Text(
              message,
              style: HomeDesign.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: HomeDesign.brandGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
