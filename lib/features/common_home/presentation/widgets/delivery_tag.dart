import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home/domain/entities/product_entity.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Quick delivery" (green, bolt) or the Standard estimate (grey, truck),
/// worded by the server for each card.
class DeliveryTag extends StatelessWidget {
  final ProductEntity product;
  final bool compact;

  const DeliveryTag({super.key, required this.product, this.compact = false});

  /// Whether the server sent a tag for this card. Only the common screens send one
  /// (Quick: "Quick delivery"; Standard: "Delivery in 1 day" before the cut-off time,
  /// "Delivery in 2 days" after it), so the older screens stay exactly as they were.
  static bool hasLabel(ProductEntity product) => product.deliveryLabel?.trim().isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    final quick = product.isQuick;
    final l10n = AppLocalizations.of(context)!;
    final label = (product.deliveryLabel?.trim().isNotEmpty ?? false)
        ? product.deliveryLabel!.trim()
        : (quick ? l10n.quickDelivery : l10n.standardDelivery);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 7, vertical: 3),
      decoration: BoxDecoration(
        color: quick ? HomeDesign.quickTagBg : HomeDesign.standardTagBg,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            quick ? Icons.bolt_rounded : Icons.local_shipping_outlined,
            size: compact ? 11 : 12,
            color: quick ? HomeDesign.quickTagInk : HomeDesign.standardTagInk,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeDesign.tag.copyWith(
                color: quick ? HomeDesign.quickTagInk : HomeDesign.standardTagInk,
                fontSize: compact ? 9.5 : 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
