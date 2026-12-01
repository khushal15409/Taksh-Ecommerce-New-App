import 'package:flutter/foundation.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';

/// Where the customer wants things delivered, in one place.
///
/// The address screens keep it up to date (the selected address), and the cart, delivery
/// charge and Go Live calls read it, so every one of them uses the same address. Nothing here
/// is persisted or computed: it only mirrors the customer's selection.
class DeliveryContext extends ChangeNotifier {
  DeliveryContext._();

  static final DeliveryContext instance = DeliveryContext._();

  String? _addressId;
  String? _pincode;
  double? _latitude;
  double? _longitude;
  String? _pincodeOverride;

  /// The selected saved address (server id), or null.
  String? get addressId => _addressId;

  /// Numeric server id of the selected address, or null (e.g. a local-only address).
  int? get serverAddressId => int.tryParse(_addressId ?? '');

  double? get latitude => _latitude;
  double? get longitude => _longitude;

  /// A pincode the customer typed or picked with "Try another pincode". It wins over the
  /// selected address until another address is selected.
  String? get pincodeOverride => _pincodeOverride;

  /// The pincode to check availability for: the typed one, else the selected address's.
  String? get pincode =>
      (_pincodeOverride != null && _pincodeOverride!.isNotEmpty)
          ? _pincodeOverride
          : (_pincode != null && _pincode!.isNotEmpty ? _pincode : null);

  bool get hasLocation => pincode != null || _addressId != null;

  /// Called by the address screens when the selection changes.
  void selectAddress(Address? address) {
    final id = address?.id;
    final pin = address?.location.postalCode?.trim();
    final lat = address?.location.latitude;
    final lng = address?.location.longitude;
    final hasCoords = lat != null && lng != null && !(lat == 0.0 && lng == 0.0);

    final changed = id != _addressId ||
        (pin ?? '') != (_pincode ?? '') ||
        (hasCoords ? lat : null) != _latitude ||
        (hasCoords ? lng : null) != _longitude;
    if (!changed) return;

    // A different address is a new choice: the typed pincode no longer applies.
    if (id != _addressId) _pincodeOverride = null;
    _addressId = (id == null || id.isEmpty) ? null : id;
    _pincode = (pin == null || pin.isEmpty) ? null : pin;
    _latitude = hasCoords ? lat : null;
    _longitude = hasCoords ? lng : null;
    notifyListeners();
  }

  /// The customer typed / picked another pincode to check availability for.
  void overridePincode(String? pincode) {
    final v = pincode?.trim();
    final next = (v == null || v.isEmpty) ? null : v;
    if (next == _pincodeOverride) return;
    _pincodeOverride = next;
    notifyListeners();
  }

  /// Logout / account switch.
  void clear() {
    if (_addressId == null &&
        _pincode == null &&
        _pincodeOverride == null &&
        _latitude == null) {
      return;
    }
    _addressId = null;
    _pincode = null;
    _pincodeOverride = null;
    _latitude = null;
    _longitude = null;
    notifyListeners();
  }
}
