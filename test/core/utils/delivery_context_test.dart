import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/core/network/api_language.dart';

void main() {
  setUp(() => DeliveryContext.instance.clear());

  test('a typed pincode wins over the address pincode until another address is chosen', () {
    final c = DeliveryContext.instance;
    expect(c.hasLocation, false);
    c.overridePincode('380001');
    expect(c.pincode, '380001');
    expect(c.hasLocation, true);
    c.overridePincode('');
    expect(c.pincode, isNull);
  });

  test('clear forgets everything and tells listeners once', () {
    final c = DeliveryContext.instance;
    var calls = 0;
    void l() => calls++;
    c.addListener(l);
    c.overridePincode('380001');
    c.clear();
    c.clear(); // nothing to clear: no second notification
    c.removeListener(l);
    expect(calls, 2);
    expect(c.pincode, isNull);
    expect(c.addressId, isNull);
  });

  test('Accept-Language only ever carries a supported language', () {
    ApiLanguage.code = 'gu';
    expect(ApiLanguage.code, 'gu');
    ApiLanguage.code = 'fr';
    expect(ApiLanguage.code, 'en');
    ApiLanguage.code = 'HI';
    expect(ApiLanguage.code, 'hi');
    ApiLanguage.code = 'en';
  });
}
