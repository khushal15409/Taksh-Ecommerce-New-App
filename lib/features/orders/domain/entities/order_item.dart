import 'package:equatable/equatable.dart';
import 'package:taksh_e_commerce/features/orders/domain/entities/order_product_variant.dart';

/// Order item entity representing a product in an order
class OrderItem extends Equatable {
  final int id;
  final int orderId;
  final int productVariantId;
  final int qty;
  final String price;

  /// Taksh charge for one piece of this item (vendor share excluded from [price]).
  final String? takshCharge;

  /// Days the customer may return this line after delivery (copied onto the
  /// order when it was placed). 0 or unknown means it cannot be returned.
  final int? returnDays;
  final String? productName;
  final String? brandName;
  final String? image;
  final DateTime createdAt;
  final DateTime updatedAt;
  final OrderProductVariant? productVariant;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productVariantId,
    required this.qty,
    required this.price,
    this.takshCharge,
    this.returnDays,
    this.productName,
    this.brandName,
    this.image,
    required this.createdAt,
    required this.updatedAt,
    this.productVariant,
  });

  @override
  List<Object?> get props => [
        id,
        orderId,
        productVariantId,
        qty,
        price,
        takshCharge,
        returnDays,
        productName,
        brandName,
        image,
        createdAt,
        updatedAt,
        productVariant,
      ];

  @override
  String toString() {
    return 'OrderItem(id: $id, name: $productName, qty: $qty, price: $price)';
  }

  /// Can this line still be returned? Mirrors the server: the order must be
  /// delivered, and now must be before delivered date + [returnDays].
  /// 0 days (or unknown) means never.
  bool canReturnAt(DateTime? deliveredAt, {DateTime? now}) {
    final days = returnDays ?? 0;
    if (days <= 0 || deliveredAt == null) return false;
    return (now ?? DateTime.now()).isBefore(deliveredAt.add(Duration(days: days)));
  }
}
