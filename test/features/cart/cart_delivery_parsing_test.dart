import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/features/cart/data/models/cart_model.dart';

Map<String, dynamic> _cart(Map<String, dynamic> extra) => {
      'items': [
        {
          'id': 1,
          'product_variant_id': 2,
          'product_name': 'Milk',
          'sku': 'M1',
          'price': '100',
          'qty': 1,
          'total': 100,
        },
      ],
      'total': 100,
      'total_with_delivery': 140.5,
      'delivery_charge': {'code': 'normal', 'price': 0},
      'charges': [
        {'type': 'delivery', 'label': 'Delivery Charge', 'amount': 40.5, 'is_discount': false},
      ],
      ...extra,
    };

void main() {
  test('the delivery block is read; the charge is only the charges line', () {
    final cart = CartModel.fromJson(_cart({
      'delivery': {'enabled': true, 'estimated': true, 'address_id': 5},
    }));
    expect(cart.delivery!.enabled, true);
    expect(cart.delivery!.estimated, true);
    expect(cart.delivery!.addressId, 5);
    expect(cart.totalWithDelivery, 140.5); // already includes the delivery charge
    expect(cart.deliveryChargePrice, 0); // stays 0: not the charge
    expect(cart.extraCharges.single.amount, 40.5);
  });

  test('an older backend has no delivery block: stays null (nothing estimated, nothing free)', () {
    final cart = CartModel.fromJson(_cart({}));
    expect(cart.delivery, isNull);
  });

  test('the delivery block survives the cache round trip', () {
    final cart = CartModel.fromJson(_cart({
      'delivery': {'enabled': true, 'estimated': false, 'address_id': 9},
    }));
    final again = CartModel.fromJson(cart.toJson());
    expect(again.delivery!.addressId, 9);
    expect(again.delivery!.estimated, false);
  });
}
