import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';

/// Widget for displaying cart item with checkbox selection
class ItemSelectorCard extends StatelessWidget {
  final CartItem item;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  const ItemSelectorCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(
          color: isSelected ? HomeDesign.brandGreen : HomeDesign.line,
          width: isSelected ? 1.6 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
        onTap: () => onChanged(!isSelected),
        borderRadius: HomeDesign.cardRadius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 12, 14, 12),
          child: Row(
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (value) => onChanged(value ?? false),
                activeColor: HomeDesign.brandGreen,
                side: const BorderSide(color: HomeDesign.inkMuted, width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 4),
              if (item.image != null)
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: HomeDesign.tint(item.productName.hashCode.abs()),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HomeDesign.line),
                  ),
                  child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.image!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        width: 50,
                        height: 50,
                        child: Icon(Icons.image_not_supported_rounded,
                            size: 20, color: HomeDesign.inkMuted),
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
                      style: HomeDesign.productName.copyWith(fontSize: 13.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'SKU: ${item.sku}',
                      style: HomeDesign.caption,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '₹${item.priceAsDouble.toStringAsFixed(2)}',
                          style: HomeDesign.productName.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: HomeDesign.brandGreenSoft,
                            borderRadius: BorderRadius.circular(
                              HomeDesign.radiusPill,
                            ),
                          ),
                          child: Text(
                            'Qty: ${item.qty}',
                            style: HomeDesign.tag,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${item.total.toStringAsFixed(2)}',
                    style: HomeDesign.price.copyWith(
                      fontSize: 16,
                      color: HomeDesign.brandGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total',
                    style: HomeDesign.caption,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
