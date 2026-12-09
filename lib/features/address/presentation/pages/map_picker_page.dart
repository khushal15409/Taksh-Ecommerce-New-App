import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';
import 'package:taksh_e_commerce/features/address/presentation/cubit/map_cubit.dart';
import 'package:taksh_e_commerce/features/address/presentation/cubit/map_state.dart';
import 'package:taksh_e_commerce/features/address/presentation/widgets/location_search_bar.dart';
import 'package:taksh_e_commerce/features/address/presentation/widgets/map_widget.dart';

/// Page for picking location on map
class MapPickerPage extends StatelessWidget {
  final Location? initialLocation;

  const MapPickerPage({super.key, this.initialLocation});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<MapCubit>(),
      child: _MapPickerView(initialLocation: initialLocation),
    );
  }
}

class _MapPickerView extends StatefulWidget {
  final Location? initialLocation;

  const _MapPickerView({this.initialLocation});

  @override
  State<_MapPickerView> createState() => _MapPickerViewState();
}

class _MapPickerViewState extends State<_MapPickerView> {
  Location? _selectedLocation;
  String? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    if (widget.initialLocation == null) {
      // Get current location on init
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<MapCubit>().getCurrentLocation();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<MapCubit, MapState>(
        listener: (context, state) {
          if (state is MapLocationSelected) {
            setState(() {
              _selectedLocation = state.location;
              _selectedAddress = state.location.formattedAddress;
            });
          } else if (state is MapError) {
            AppErrorToast.show(context, message: state.message);
          } else if (state is MapPermissionDenied) {
            _showPermissionDialog(context);
          }
        },
        builder: (context, state) {
          // Use selected location or initial location or default
          final currentLocation =
              _selectedLocation ??
              widget.initialLocation ??
              const Location(latitude: 20.5937, longitude: 78.9629);

          return Stack(
            children: [
              MapWidget(
                initialLocation: currentLocation,
                onLocationChanged: (location) {
                  context.read<MapCubit>().selectLocation(
                    location.latitude,
                    location.longitude,
                  );
                },
                // Shown above the address card instead (the card covers the
                // map's bottom corner).
                showCurrentLocationButton: false,
                onCurrentLocationPressed: () {
                  context.read<MapCubit>().getCurrentLocation();
                },
              ),

              // Top bar with search
              SafeArea(
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Back button
                          MapRoundButton(
                            icon: Icons.arrow_back_rounded,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),

                          // Search bar
                          Expanded(
                            child: LocationSearchBar(
                              onSearch: (query) {
                                context.read<MapCubit>().searchPlaces(query);
                              },
                              onLocationSelected: (location) {
                                context.read<MapCubit>().selectPlace(location);
                              },
                              onSuggestionSelected: (suggestion) {
                                context
                                    .read<MapCubit>()
                                    .selectSuggestion(suggestion);
                              },
                              suggestions: state is MapSuggestionsLoaded
                                  ? state.suggestions
                                  : const [],
                              searchResults: state is MapSearchResults
                                  ? state.places
                                  : [],
                              isLoading: state is MapLoading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // "My location" button, then the card with the address.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: MapRoundButton(
                        icon: Icons.my_location_rounded,
                        onPressed: () {
                          context.read<MapCubit>().getCurrentLocation();
                        },
                      ),
                    ),
                    Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(26),
                      topRight: Radius.circular(26),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 24,
                        offset: Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Drag handle
                          Center(
                            child: Container(
                              width: 44,
                              height: 5,
                              decoration: BoxDecoration(
                                color: HomeDesign.line,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Address info
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6FBF4),
                              borderRadius: BorderRadius.circular(HomeDesign.radiusTile),
                              border: Border.all(color: HomeDesign.searchBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: HomeDesign.brandGreenSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.location_on_rounded,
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
                                        'Selected Location',
                                        style: HomeDesign.caption.copyWith(
                                          color: HomeDesign.brandGreenDark,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _selectedAddress ?? 'Loading address...',
                                        style: HomeDesign.productName.copyWith(
                                          fontSize: 14.5,
                                          height: 1.3,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Confirm button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: _selectedLocation != null
                                  ? () {
                                      Navigator.of(context).pop({
                                        'location': _selectedLocation,
                                        'address': _selectedAddress,
                                      });
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: HomeDesign.brandGreen,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: HomeDesign.line,
                                disabledForegroundColor: HomeDesign.inkMuted,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.check_circle_rounded, size: 20),
                              label: const Text(
                                'Confirm Location',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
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

              // Loading overlay
              if (state is MapLoading && state.message != 'Searching...')
                Container(
                  color: Colors.black.withOpacity(0.25),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: HomeDesign.cardRadius,
                        boxShadow: HomeDesign.cardShadow,
                      ),
                      child: const CircularProgressIndicator(color: HomeDesign.brandGreen),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(color: HomeDesign.brandGreenSoft, shape: BoxShape.circle),
          child: const Icon(Icons.location_on_rounded, color: HomeDesign.brandGreen, size: 28),
        ),
        title: const Text('Location Permission Required'),
        content: const Text(
          'This app needs location permission to show your current location on the map. Please enable location permission in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: HomeDesign.inkSoft),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: HomeDesign.brandGreen),
            onPressed: () {
              Navigator.of(context).pop();
              Geolocator.openAppSettings();
              Geolocator.openLocationSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
