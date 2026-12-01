import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/features/checkout/data/delivery_charge_api.dart';

void main() {
  test('quote: server total, line and shops are read as sent', () {
    final q = DeliveryChargeQuote.fromJson({
      'delivery_type': 'normal',
      'address_id': 5,
      'estimated': false,
      'enabled': true,
      'shops': [
        {'vendor_id': 3, 'shop_name': 'RELISH', 'distance_km': 11.12, 'distance_known': true, 'amount': 30},
        {'vendor_id': 7, 'shop_name': 'Fresh Mart', 'distance_km': 0, 'distance_known': false, 'amount': 10.5},
      ],
      'total': 40.5,
      'line': {'type': 'delivery', 'label': 'Delivery Charge', 'amount': 40.5, 'is_discount': false},
    });
    expect(q.hasCharge, true);
    expect(q.total, 40.5);
    expect(q.shops.length, 2);
    expect(q.shops[0].distanceKm, 11.12);
    expect(q.shops[1].distanceKm, isNull); // distance not known: not shown as 0 km
  });

  test('quote disabled: no charge, no line', () {
    final q = DeliveryChargeQuote.fromJson({'enabled': false, 'shops': [], 'total': 0, 'line': null});
    expect(q.hasCharge, false);
  });
}
