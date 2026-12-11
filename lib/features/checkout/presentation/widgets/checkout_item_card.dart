import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';

/// Widget for displaying checkout item (read-only)
class CheckoutItemCard extends StatelessWidget {
  final CartItem item;

  const CheckoutItemCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final tint = light
        ? HomeDesign.tint(item.productName.hashCode.abs())
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    final bodyColor = Theme.of(context).textTheme.bodyMedium?.color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (item.image != null)
            Container(
              width: 58,
              height: 58,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(12),
                border: light ? Border.all(color: HomeDesign.line) : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.image!,
                  width: 46,
                  height: 46,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(Icons.image_not_supported_rounded,
                          size: 20,
                          color: light
                              ? HomeDesign.inkMuted
                              : Theme.of(context).disabledColor),
                    );
                  },
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: light
                      ? HomeDesign.productName.copyWith(fontSize: 13.5)
                      : HomeDesign.productName
                          .copyWith(fontSize: 13.5, color: bodyColor),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.variantName != null &&
                    item.variantName!.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.variantName!,
                    style: light
                        ? HomeDesign.caption
                        : HomeDesign.caption.copyWith(color: bodyColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Qty: ${item.qty}',
                  style: HomeDesign.caption.copyWith(
                    color: light ? HomeDesign.inkSoft : bodyColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '₹${(item.total).toStringAsFixed(2)}',
            style: light
                ? HomeDesign.price.copyWith(fontSize: 15)
                : HomeDesign.price.copyWith(fontSize: 15, color: bodyColor),
          ),
        ],
      ),
    );
  }
}
