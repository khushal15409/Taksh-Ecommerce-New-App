import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/core/utils/quick_location.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a place picked while signed out is used for Quick, before the GPS fix', () async {
    SharedPreferences.setMockInitialValues({});
    await GuestLocation.instance.save(
      latitude: 22.7196,
      longitude: 75.8577,
      pincode: '452001',
      label: 'Indore - 452001',
    );

    final loc = resolveQuickLocation(
      deviceLatitude: 12.9,
      deviceLongitude: 77.6,
      deviceAllowed: true,
    );
    expect(loc?.latitude, 22.7196);
    expect(loc?.pincode, '452001');
    expect(GuestLocation.instance.label, 'Indore - 452001');
  });

  test('an invalid place is not saved', () async {
    SharedPreferences.setMockInitialValues({});
    final before = GuestLocation.instance.asQuickLocation;
    await GuestLocation.instance.save(latitude: 0, longitude: 0);
    expect(GuestLocation.instance.asQuickLocation, before);
  });
}
