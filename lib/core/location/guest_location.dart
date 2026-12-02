import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/utils/quick_location.dart';

/// The place a visitor who has not signed in chose for Quick delivery.
///
/// Kept on the phone so the choice survives restarts. It is only a fallback:
/// a signed-in customer's selected / saved address always comes first.
class GuestLocation extends ChangeNotifier {
  GuestLocation._();
  static final GuestLocation instance = GuestLocation._();

  static const _kLat = 'guest_location_lat';
  static const _kLng = 'guest_location_lng';
  static const _kPin = 'guest_location_pincode';
  static const _kLabel = 'guest_location_label';

  double? _latitude;
  double? _longitude;
  String _pincode = '';
  String _label = '';
  bool _loaded = false;

  bool get hasLocation => isValidCoordinatePair(_latitude, _longitude);
  String get pincode => _pincode;

  /// Short text for the address bar, e.g. "Indore - 452001".
  String get label => _label;

  /// The location in the form the Quick requests use, or null when none is saved.
  QuickLocation? get asQuickLocation => hasLocation
      ? QuickLocation(
          latitude: _latitude!,
          longitude: _longitude!,
          pincode: _pincode,
          source: QuickLocationSource.device,
        )
      : null;

  /// Reads the saved choice once. Never throws: no storage just means no location.
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_kLat);
      final lng = prefs.getDouble(_kLng);
      if (!isValidCoordinatePair(lat, lng)) return;
      _latitude = lat;
      _longitude = lng;
      _pincode = prefs.getString(_kPin) ?? '';
      _label = prefs.getString(_kLabel) ?? '';
      notifyListeners();
    } catch (_) {
      // keep going without a saved location
    }
  }

  Future<void> save({
    required double latitude,
    required double longitude,
    String pincode = '',
    String label = '',
  }) async {
    if (!isValidCoordinatePair(latitude, longitude)) return;
    _loaded = true;
    _latitude = latitude;
    _longitude = longitude;
    _pincode = pincode.trim();
    _label = label.trim();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_kLat, latitude);
      await prefs.setDouble(_kLng, longitude);
      await prefs.setString(_kPin, _pincode);
      await prefs.setString(_kLabel, _label);
    } catch (_) {
      // still usable for this session
    }
  }
}

/// Remembers that the "Set your location" welcome popup was shown, so it comes
/// only the first time the app is opened.
class LocationWelcomePrompt {
  static const _key = 'location_welcome_prompt_shown';

  static Future<bool> wasShown() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (_) {
      // No storage: do not nag on every start.
      return true;
    }
  }

  static Future<void> markShown() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (_) {}
  }
}
