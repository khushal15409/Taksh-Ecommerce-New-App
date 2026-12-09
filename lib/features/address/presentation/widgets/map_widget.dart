import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';

/// A widget to display Google Maps with a draggable pin
class MapWidget extends StatefulWidget {
  final Location initialLocation;
  final ValueChanged<Location>? onLocationChanged;
  final bool showCurrentLocationButton;
  final VoidCallback? onCurrentLocationPressed;

  const MapWidget({
    super.key,
    required this.initialLocation,
    this.onLocationChanged,
    this.showCurrentLocationButton = true,
    this.onCurrentLocationPressed,
  });

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  bool _isMapMoving = false;
  bool _hasUserMovedMap = false;
  bool _isProgrammaticCameraMove = false;

  @override
  void initState() {
    super.initState();
    _currentPosition = LatLng(
      widget.initialLocation.latitude,
      widget.initialLocation.longitude,
    );
  }

  @override
  void didUpdateWidget(MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialLocation != oldWidget.initialLocation) {
      _currentPosition = LatLng(
        widget.initialLocation.latitude,
        widget.initialLocation.longitude,
      );
      _animateToPosition(_currentPosition!);
    }
  }

  Future<void> _animateToPosition(LatLng position) async {
    final controller = _mapController;
    if (controller == null) return;

    _isProgrammaticCameraMove = true;
    try {
      await controller.animateCamera(CameraUpdate.newLatLngZoom(position, 15));
    } finally {
      _isProgrammaticCameraMove = false;
    }
  }

  void _onCameraMove(CameraPosition position) {
    if (_isProgrammaticCameraMove) {
      _currentPosition = position.target;
      return;
    }

    setState(() {
      _hasUserMovedMap = true;
      _isMapMoving = true;
      _currentPosition = position.target;
    });
  }

  void _onCameraIdle() {
    if (_isProgrammaticCameraMove || !_hasUserMovedMap) {
      return;
    }

    setState(() {
      _hasUserMovedMap = false;
      _isMapMoving = false;
    });

    if (_currentPosition != null) {
      final location = Location(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
      );
      widget.onLocationChanged?.call(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Google Map
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _currentPosition!,
            zoom: 15,
          ),
          onMapCreated: (controller) {
            _mapController = controller;
            // The location may have arrived before the map was ready.
            if (_currentPosition != null) {
              _animateToPosition(_currentPosition!);
            }
          },
          onCameraMove: _onCameraMove,
          onCameraIdle: _onCameraIdle,
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: false,
        ),

        // Center pin: lifts while the map moves, its shadow stays on the spot.
        IgnorePointer(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSlide(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  offset: Offset(0, _isMapMoving ? -0.18 : 0),
                  child: const MapPin(),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: _isMapMoving ? 12 : 20,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(_isMapMoving ? 0.12 : 0.22),
                    borderRadius: const BorderRadius.all(Radius.elliptical(10, 3)),
                  ),
                ),
                // The pin's point sits on the map's centre.
                const SizedBox(height: MapPin.height + 6),
              ],
            ),
          ),
        ),

        // Current location button
        if (widget.showCurrentLocationButton)
          Positioned(
            right: 16,
            bottom: 16,
            child: MapRoundButton(
              icon: Icons.my_location_rounded,
              onPressed: widget.onCurrentLocationPressed,
            ),
          ),

        // Loading indicator when map is moving
        if (_isMapMoving)
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  border: Border.all(
                    color: HomeDesign.brandGreen.withOpacity(0.2),
                  ),
                  boxShadow: HomeDesign.cardShadow,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(HomeDesign.brandGreen),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Updating location...',
                      style: TextStyle(color: HomeDesign.ink, fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}


/// The location pin of the map screens: a green drop with a white centre.
class MapPin extends StatelessWidget {
  static const double height = 52;

  const MapPin({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: height,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Point of the drop.
          Positioned(
            bottom: 0,
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(width: 16, height: 16, color: HomeDesign.brandGreenDark),
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreen,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x400E7A32), blurRadius: 12, offset: Offset(0, 5)),
              ],
            ),
            child: const Icon(Icons.home_rounded, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Round white map control (e.g. "my location") with a green icon.
class MapRoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const MapRoundButton({super.key, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: HomeDesign.line)),
      elevation: 4,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: HomeDesign.brandGreen, size: 22),
        ),
      ),
    );
  }
}
