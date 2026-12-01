import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/core/utils/delivery_charge_line.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/extra_charge.dart';

void main() {
  test('a delivery charge line is found by its type or its label', () {
    expect(
      hasDeliveryChargeLine(const [
        ExtraCharge(type: 'delivery', label: 'Delivery Charge', amount: 40.5, isDiscount: false),
      ]),
      true,
    );
    expect(
      hasDeliveryChargeLine(const [
        ExtraCharge(type: 'other', label: 'Quick Delivery Fee', amount: 20, isDiscount: false),
      ]),
      true,
    );
  });

  test('no delivery line: platform fee, coupon and zero amounts do not count', () {
    expect(
      hasDeliveryChargeLine(const [
        ExtraCharge(type: 'platform_fee', label: 'Platform Fees', amount: 9, isDiscount: false),
        ExtraCharge(type: 'coupon', label: 'Free delivery coupon', amount: -50, isDiscount: true),
        ExtraCharge(type: 'delivery', label: 'Delivery Charge', amount: 0, isDiscount: false),
      ]),
      false,
    );
    expect(hasDeliveryChargeLine(const []), false);
  });
}
