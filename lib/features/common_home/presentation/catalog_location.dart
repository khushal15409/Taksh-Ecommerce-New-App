import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/core/utils/quick_location.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_cubit.dart';

/// The customer's location for the common screens, with the same precedence as
/// the rest of the app ([resolveQuickLocation]): selected address, saved
/// address, place picked while signed out, device location. Never invented.
class CatalogLocationSnapshot {
  /// Signed in and the addresses are still loading: wait before asking the
  /// server, so it is not asked twice (once without the address).
  final bool pending;
  final CatalogLocation location;

  /// The address being delivered to, for the header (null when none chosen).
  final Address? selectedAddress;

  const CatalogLocationSnapshot({
    required this.pending,
    required this.location,
    this.selectedAddress,
  });

  bool get hasLocation => location.hasCoordinates || (location.pincode?.isNotEmpty ?? false);
}

CatalogLocationSnapshot readCatalogLocation(BuildContext context) {
  final signedIn = context.read<AuthBloc>().state is Authenticated;
  Address? selected;
  var saved = const <Address>[];
  var pending = false;

  if (signedIn) {
    final state = context.read<AddressBloc>().state;
    switch (state) {
      case AddressesLoaded():
        selected = state.selectedAddress;
        saved = state.addresses;
      case AddressOperationSuccess():
        selected = state.selectedAddress;
        saved = state.addresses;
      case AddressOperationError():
        selected = state.selectedAddress;
        saved = state.addresses;
      case AddressError():
        break;
      default:
        pending = true; // AddressInitial / AddressLoading
    }
  }

  final splash = context.read<SplashCubit>();
  final device = splash.currentLocation;
  final resolved = resolveQuickLocation(
    selected: selected,
    saved: saved,
    deviceLatitude: device?.latitude,
    deviceLongitude: device?.longitude,
    deviceAllowed: splash.hasLocationPermission,
  );

  CatalogLocation location;
  if (resolved != null) {
    location = CatalogLocation(
      latitude: resolved.latitude,
      longitude: resolved.longitude,
      pincode: resolved.pincode.isEmpty ? null : resolved.pincode,
    );
  } else if ((selected?.location.postalCode ?? '').isNotEmpty) {
    // Address without map coordinates: its pincode still lets the server judge.
    location = CatalogLocation(pincode: selected!.location.postalCode);
  } else {
    location = CatalogLocation.none;
  }

  return CatalogLocationSnapshot(
    pending: pending,
    location: location,
    selectedAddress: selected,
  );
}

/// Short text for the header: "Ahmedabad - 380015", the guest's picked place,
/// or null when nothing is known.
String? catalogLocationLabel(CatalogLocationSnapshot snapshot) {
  final address = snapshot.selectedAddress;
  if (address != null) {
    final city = address.location.city?.trim() ?? '';
    final pin = address.location.postalCode?.trim() ?? '';
    final place = city.isNotEmpty ? city : address.displayLabel;
    return pin.isNotEmpty ? '$place - $pin' : place;
  }
  final guest = GuestLocation.instance;
  if (guest.hasLocation && guest.label.trim().isNotEmpty) return guest.label.trim();
  return null;
}
