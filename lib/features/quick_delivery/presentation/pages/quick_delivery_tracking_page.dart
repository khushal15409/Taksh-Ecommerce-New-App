import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/quick_delivery/domain/entities/quick_delivery_tracking.dart';
import 'package:taksh_e_commerce/features/quick_delivery/presentation/cubit/quick_delivery_tracking_cubit.dart';
import 'package:taksh_e_commerce/features/quick_delivery/presentation/cubit/quick_delivery_tracking_state.dart';

class QuickDeliveryTrackingPage extends StatefulWidget {
  final int orderId;
  final String? orderNumber;
  final double? customerLatitude;
  final double? customerLongitude;

  const QuickDeliveryTrackingPage({
    super.key,
    required this.orderId,
    this.orderNumber,
    this.customerLatitude,
    this.customerLongitude,
  });

  @override
  State<QuickDeliveryTrackingPage> createState() =>
      _QuickDeliveryTrackingPageState();
}

class _QuickDeliveryTrackingPageState extends State<QuickDeliveryTrackingPage> {
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hasValidCustomerCoordinates =
          _isValidLatitude(widget.customerLatitude) &&
          _isValidLongitude(widget.customerLongitude);

      final customerLocation = hasValidCustomerCoordinates
          ? GeoPoint(
              latitude: widget.customerLatitude!,
              longitude: widget.customerLongitude!,
            )
          : null;

      context.read<QuickDeliveryTrackingCubit>().startTracking(
        orderId: widget.orderId,
        customerLocation: customerLocation,
      );
    });
  }

  bool _isValidLatitude(double? value) {
    if (value == null) return false;
    if (!value.isFinite) return false;
    if (value == 0) return false;
    return value >= -90 && value <= 90;
  }

  bool _isValidLongitude(double? value) {
    if (value == null) return false;
    if (!value.isFinite) return false;
    if (value == 0) return false;
    return value >= -180 && value <= 180;
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && mounted) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, _pageBg),
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: HomeDesign.ink),
            onPressed: () => context.go(AppRoutes.home),
          ),
          title: Text(
            'Quick Delivery Tracking',
            style: HomeDesign.headerStrong.copyWith(fontSize: 17),
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: HomeDesign.line),
          ),
        ),
        body: Container(
          color: AppBackground.scaffold(context, _pageBg),
          child:
              BlocConsumer<
                QuickDeliveryTrackingCubit,
                QuickDeliveryTrackingState
              >(
                listener: (context, state) {
                  _focusMap(state);
                },
                builder: (context, state) {
                  final isLoading =
                      state.status == QuickDeliveryTrackingStatus.loading;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OrderCard(
                          orderId: widget.orderId,
                          orderNumber: widget.orderNumber,
                          orderStatus: state.orderStatus,
                          updatedAt: state.lastUpdatedAt,
                        ),
                        const SizedBox(height: 12),
                        _buildMapSection(state, isLoading),
                        const SizedBox(height: 12),
                        _StatusCard(
                          message: _statusMessage(state),
                          isError:
                              state.status == QuickDeliveryTrackingStatus.error,
                        ),
                      ],
                    ),
                  );
                },
              ),
        ),
      ),
    );
  }

  Widget _buildMapSection(QuickDeliveryTrackingState state, bool isLoading) {
    final customer = state.customerLocation;
    final hasCustomerLocation = customer != null;

    final initialTarget = customer != null
        ? LatLng(customer.latitude, customer.longitude)
        : const LatLng(20.5937, 78.9629);

    final rider = state.riderLocation;
    final store = state.storeLocation;

    final markers = <Marker>{
      if (customer != null)
        Marker(
          markerId: const MarkerId('customer'),
          position: LatLng(customer.latitude, customer.longitude),
          infoWindow: const InfoWindow(title: 'Delivery address'),
        ),
      if (store != null)
        Marker(
          markerId: const MarkerId('store'),
          position: LatLng(store.latitude, store.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(title: 'Store'),
        ),
      if (rider != null)
        Marker(
          markerId: const MarkerId('rider'),
          position: LatLng(rider.latitude, rider.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'Delivery partner'),
        ),
    };

    return Container(
      decoration: _cardDecoration,
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 320,
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialTarget,
                zoom: hasCustomerLocation ? 15 : 4,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                _focusMap(state);
              },
              markers: markers,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
            ),
            if (!hasCustomerLocation)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(HomeDesign.radiusTile),
                    boxShadow: HomeDesign.cardShadow,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        if (isLoading)
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: HomeDesign.brandGreen),
                          )
                        else
                          Icon(Icons.location_searching_rounded, size: 16, color: HomeDesign.brandGreen),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isLoading
                                ? 'Loading map and your location...'
                                : 'Delivery location will appear here shortly.',
                            style: HomeDesign.caption.copyWith(color: HomeDesign.inkSoft),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
          ),
          // What the map's pins mean.
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 10, 6, 6),
            child: Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _Legend(color: Color(0xFFE53935), label: 'Delivery address'),
                _Legend(color: Color(0xFF2E9E48), label: 'Store'),
                _Legend(color: Color(0xFF2196F3), label: 'Delivery partner'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusMessage(QuickDeliveryTrackingState state) {
    if (state.status == QuickDeliveryTrackingStatus.error) {
      return state.errorMessage ??
          'Unable to fetch delivery updates right now.';
    }

    if (state.hasRiderLocation) {
      return 'Rider is nearby. Live location is visible on the map.';
    }

    // before a rider is on the way the map shows the delivery address and the store
    if (state.hasCustomerLocation &&
        state.message.toLowerCase().contains('not yet available')) {
      return 'Your order is being prepared. The delivery partner will appear on the map once the order is on its way.';
    }

    if (state.message.trim().isNotEmpty) {
      return state.message;
    }

    return 'Waiting for rider to enter your 1km delivery perimeter.';
  }

  /// Shows everything we know on the map: the delivery address, the store and the rider (when moving).
  Future<void> _focusMap(QuickDeliveryTrackingState state) async {
    final controller = _mapController;
    if (controller == null) return;

    final points = <LatLng>[
      if (state.customerLocation != null)
        LatLng(state.customerLocation!.latitude, state.customerLocation!.longitude),
      if (state.storeLocation != null)
        LatLng(state.storeLocation!.latitude, state.storeLocation!.longitude),
      if (state.riderLocation != null)
        LatLng(state.riderLocation!.latitude, state.riderLocation!.longitude),
    ];
    if (points.isEmpty) return;

    final minLat = points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b);
    final maxLat = points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b);
    final minLng = points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b);
    final maxLng = points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b);

    try {
      if ((maxLat - minLat).abs() < 0.0005 && (maxLng - minLng).abs() < 0.0005) {
        await controller.animateCamera(CameraUpdate.newLatLngZoom(points.first, 16));
      } else {
        await controller.animateCamera(
          CameraUpdate.newLatLngBounds(
            LatLngBounds(
              southwest: LatLng(minLat, minLng),
              northeast: LatLng(maxLat, maxLng),
            ),
            60,
          ),
        );
      }
    } catch (_) {
      // the map is not laid out yet; the next update focuses it again
    }
  }
}

class _OrderCard extends StatelessWidget {
  final int orderId;
  final String? orderNumber;
  final String orderStatus;
  final DateTime? updatedAt;

  const _OrderCard({
    required this.orderId,
    required this.orderNumber,
    required this.orderStatus,
    required this.updatedAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.delivery_dining_rounded, color: HomeDesign.brandGreen, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    orderNumber?.isNotEmpty == true
                        ? 'Order #$orderNumber'
                        : 'Order ID: $orderId',
                    style: HomeDesign.headerStrong,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_shipping_rounded, size: 15, color: HomeDesign.brandGreenDark),
                      const SizedBox(width: 6),
                      Text(
                        orderStatus.isEmpty ? 'Pending' : orderStatus.toUpperCase(),
                        style: HomeDesign.badge.copyWith(color: HomeDesign.brandGreenDark, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (updatedAt != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.schedule_rounded, size: 16, color: HomeDesign.inkMuted),
                  const SizedBox(width: 6),
                  Text(
                    'Updated: ${_formatTime(updatedAt!)}',
                    style: HomeDesign.caption,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _StatusCard extends StatelessWidget {
  final String message;
  final bool isError;

  const _StatusCard({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final tone = isError ? HomeDesign.discountRed : HomeDesign.brandGreen;
    return Container(
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFEFEF) : const Color(0xFFF1FAEE),
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: tone.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(
                isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
                color: tone,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: HomeDesign.body.copyWith(color: HomeDesign.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


const Color _pageBg = Color(0xFFF4F7F4);

const BoxDecoration _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: HomeDesign.cardRadius,
  border: Border.fromBorderSide(BorderSide(color: HomeDesign.line)),
  boxShadow: HomeDesign.softShadow,
);

/// A coloured dot and what it marks on the map.
class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: HomeDesign.caption.copyWith(color: HomeDesign.inkSoft)),
      ],
    );
  }
}
