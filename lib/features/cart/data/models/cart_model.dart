import 'package:taksh_e_commerce/core/utils/money_format.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/cart/data/models/extra_charge_model.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart.dart';
import 'package:taksh_e_commerce/features/cart/data/models/cart_item_model.dart';

class CartModel extends Cart {
  final List<CartItemModel> itemModels;

  const CartModel({
    required this.itemModels,
    required super.total,
    super.guestToken,
    super.extraCharges,
    super.deliveryChargeCode,
    super.deliveryEstimatedMinutes,
    super.deliveryChargePrice,
    super.totalWithDelivery,
    super.delivery,
  }) : super(items: itemModels);

  factory CartModel.fromJson(DataMap json) {
    final itemsRaw = (json['items'] as List<dynamic>?) ?? const [];

    final itemModels = itemsRaw.map((raw) {
      final itemJson = (raw as Map).cast<String, dynamic>();
      return CartItemModel.fromJson(itemJson);
    }).toList();

    // Amounts keep their paise (no truncation to whole rupees).
    final total = parseMoney(json['total']) ?? 0.0;
    final totalWithDelivery = parseMoney(json['total_with_delivery']);

    final deliveryChargeRaw = json['delivery_charge'];
    final deliveryCharge = deliveryChargeRaw is Map
        ? deliveryChargeRaw.cast<String, dynamic>()
        : const <String, dynamic>{};

    final deliveryChargeCode = deliveryCharge['code']?.toString();
    final deliveryEstimatedMinutesRaw = deliveryCharge['estimated_minutes'];
    final deliveryEstimatedMinutes = deliveryEstimatedMinutesRaw is num
        ? deliveryEstimatedMinutesRaw.toInt()
        : int.tryParse(deliveryEstimatedMinutesRaw?.toString() ?? '');
    final deliveryChargePriceRaw = deliveryCharge['price'];
    final deliveryChargePrice = deliveryChargePriceRaw is num
        ? deliveryChargePriceRaw.toDouble()
        : double.tryParse(deliveryChargePriceRaw?.toString() ?? '');

    // `delivery` is new: missing (older backend) stays null, never "enabled" or "free".
    final deliveryRaw = json['delivery'];
    CartDelivery? delivery;
    if (deliveryRaw is Map) {
      bool b(dynamic v) => v is bool ? v : (v is num ? v != 0 : '$v' == 'true' || '$v' == '1');
      final rawAddress = deliveryRaw['address_id'];
      delivery = CartDelivery(
        enabled: b(deliveryRaw['enabled']),
        estimated: b(deliveryRaw['estimated']),
        addressId: rawAddress is num ? rawAddress.toInt() : int.tryParse('${rawAddress ?? ''}'),
      );
    }

    final chargesRaw = (json['charges'] as List<dynamic>?) ?? const [];
    final extraCharges = chargesRaw
        .whereType<Map>()
        .map((raw) => ExtraChargeModel.fromJson(raw.cast<String, dynamic>()))
        .toList();

    return CartModel(
      itemModels: itemModels,
      total: total,
      guestToken: json['guest_token'] as String?,
      extraCharges: extraCharges,
      deliveryChargeCode: deliveryChargeCode,
      deliveryEstimatedMinutes: deliveryEstimatedMinutes,
      deliveryChargePrice: deliveryChargePrice,
      totalWithDelivery: totalWithDelivery,
      delivery: delivery,
    );
  }

  DataMap toJson() => {
    'total': total,
    'total_with_delivery': totalWithDelivery,
    if (delivery != null)
      'delivery': {
        'enabled': delivery!.enabled,
        'estimated': delivery!.estimated,
        'address_id': delivery!.addressId,
      },
    'guest_token': guestToken,
    'items': itemModels.map((e) => e.toJson()).toList(),
    'delivery_charge': {
      'code': deliveryChargeCode,
      'estimated_minutes': deliveryEstimatedMinutes,
      'price': deliveryChargePrice,
    },
    'charges': extraCharges
        .map((charge) => ExtraChargeModel.fromEntity(charge).toJson())
        .toList(),
  };
}
