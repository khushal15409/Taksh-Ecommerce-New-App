import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/extra_charge.dart';

/// Whether the server's bill lines (`charges`) already carry a delivery charge.
///
/// When they do, that line IS the delivery charge (and `total_with_delivery` already includes
/// it): the app must not show "Free delivery" next to it, must not add it again, and must not
/// use `delivery_charge.price` (it stays 0) as the charge.
bool hasDeliveryChargeLine(Iterable<ExtraCharge> charges) => charges.any(
      (c) =>
          !c.isDiscount &&
          c.amount > 0 &&
          (c.type.toLowerCase() == 'delivery' ||
              c.label.toLowerCase().contains('delivery')),
    );

/// Shown under the bill when the delivery charge is only an estimate (no chosen address yet).
class EstimatedDeliveryNote extends StatelessWidget {
  const EstimatedDeliveryNote({super.key});

  static const message =
      'Delivery charge is an estimate. It is confirmed once you choose your delivery address.';

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 14, color: Colors.black54),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}
