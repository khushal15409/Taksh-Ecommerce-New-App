import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/core/utils/quick_location.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_event.dart';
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

/// Tells [onChanged] the customer's catalog location every time it may have
/// changed: another address selected (or the addresses finished loading), a
/// place picked while signed out, the device location found, sign in / out.
/// Never while the addresses are still loading. The screen compares
/// `location.key` with what it last loaded and reloads only when it differs.
///
/// Safe on any screen: when a bloc is not reachable it is simply not watched.
class CatalogLocationListener extends StatefulWidget {
  final ValueChanged<CatalogLocation> onChanged;
  final Widget child;

  const CatalogLocationListener({super.key, required this.onChanged, required this.child});

  @override
  State<CatalogLocationListener> createState() => _CatalogLocationListenerState();
}

class _CatalogLocationListenerState extends State<CatalogLocationListener> {
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    GuestLocation.instance.addListener(_check);
    GuestLocation.instance.ensureLoaded();
    void watch<T extends BlocBase<Object?>>() {
      try {
        _subscriptions.add(context.read<T>().stream.listen((_) => _check()));
      } catch (_) {
        // Not provided above this screen: nothing to watch.
      }
    }

    watch<AuthBloc>();
    watch<AddressBloc>();
    watch<SplashCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAddressesIfNeeded();
      _check();
    });
  }

  /// Signed in but the addresses were never asked for: ask, so the screen
  /// does not wait for them forever.
  void _loadAddressesIfNeeded() {
    if (!mounted) return;
    try {
      if (context.read<AuthBloc>().state is! Authenticated) return;
      final bloc = context.read<AddressBloc>();
      if (bloc.state is AddressInitial) bloc.add(const LoadAddressesEvent());
    } catch (_) {
      // Blocs not reachable here.
    }
  }

  void _check() {
    if (!mounted) return;
    final CatalogLocationSnapshot snapshot;
    try {
      snapshot = readCatalogLocation(context);
    } catch (_) {
      return; // location blocs not reachable here
    }
    if (snapshot.pending) return;
    widget.onChanged(snapshot.location);
  }

  @override
  void dispose() {
    GuestLocation.instance.removeListener(_check);
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
