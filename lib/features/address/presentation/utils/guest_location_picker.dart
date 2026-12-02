import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';
import 'package:taksh_e_commerce/features/address/presentation/pages/map_picker_page.dart';

/// Lets a visitor who is not signed in pick where to deliver, on the map, and
/// remembers it. Returns true when a location was chosen.
Future<bool> pickGuestLocation(BuildContext context) async {
  final guest = GuestLocation.instance;
  await guest.ensureLoaded();
  if (!context.mounted) return false;

  final q = guest.asQuickLocation;
  final result = await Navigator.of(context).push<dynamic>(
    MaterialPageRoute(
      builder: (_) => MapPickerPage(
        initialLocation: q == null
            ? null
            : Location(latitude: q.latitude, longitude: q.longitude, postalCode: q.pincode),
      ),
    ),
  );

  if (result is! Map) return false;
  final location = result['location'];
  if (location is! Location) return false;

  final city = (location.city ?? '').trim();
  final pin = (location.postalCode ?? '').trim();
  final label = [city, pin].where((e) => e.isNotEmpty).join(' - ');
  await guest.save(
    latitude: location.latitude,
    longitude: location.longitude,
    pincode: pin,
    label: label.isNotEmpty ? label : ((result['address'] as String?) ?? 'Selected location'),
  );
  return true;
}
