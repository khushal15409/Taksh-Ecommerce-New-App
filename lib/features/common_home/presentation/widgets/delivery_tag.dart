import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home/domain/entities/product_entity.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Delivery time badge of a product card, worded by the server for each card:
/// Quick (green, bolt) "30 min", or the Standard estimate (grey, truck)
/// "1 day" / "2 days". Only the icon and the time, never the word "delivery".
class DeliveryTag extends StatelessWidget {
  final ProductEntity product;
  final bool compact;

  const DeliveryTag({super.key, required this.product, this.compact = false});

  /// Whether the server sent a tag for this card. Only the common screens send one
  /// (Quick: "30 min"; Standard: "1 day" before the cut-off time, "2 days" after it),
  /// so the older screens stay exactly as they were.
  static bool hasLabel(ProductEntity product) => product.deliveryLabel?.trim().isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    return DeliveryBadge(
      quick: product.isQuick,
      label: product.deliveryLabel,
      compact: compact,
    );
  }
}

/// The badge itself: delivery icon + time ("30 min", "1 day", "2 days").
/// Used by every product card (common, category and home cards).
class DeliveryBadge extends StatelessWidget {
  /// Quick (bolt, green) or Standard (truck, grey).
  final bool quick;

  /// Text from the server, if any. Older wording such as "Delivery in 1 day"
  /// is cut down to "1 day"; without a number the default time is shown.
  final String? label;
  final bool compact;

  const DeliveryBadge({
    super.key,
    required this.quick,
    this.label,
    this.compact = false,
  });

  static final RegExp _words = RegExp(
    r'\b(delivery|delivered|deliver|in|within|by|quick|express|standard)\b',
    caseSensitive: false,
  );

  /// Just the time part of [raw] ("Delivery in 1 day" -> "1 day"), or the
  /// default time when no number is left ("Quick delivery" -> "30 min").
  static String shortText(String? raw, {required bool quick, required AppLocalizations l10n}) {
    var text = (raw ?? '').replaceAll(_words, ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    text = text.replaceAll(RegExp(r'^[\s:\-–,.]+|[\s:\-–,.]+$'), '');
    if (text.isEmpty || !RegExp(r'\d').hasMatch(text)) {
      return quick ? l10n.deliveryBadgeQuick : l10n.deliveryBadgeStandard;
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = quick ? HomeDesign.quickTagInk : HomeDesign.standardTagInk;
    final text = shortText(label, quick: quick, l10n: l10n);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 7, vertical: 3),
      decoration: BoxDecoration(
        color: quick ? HomeDesign.quickTagBg : HomeDesign.standardTagBg,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        border: Border.all(color: ink.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            quick ? Icons.bolt_rounded : Icons.local_shipping_outlined,
            size: compact ? 11 : 12,
            color: ink,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeDesign.tag.copyWith(
                color: ink,
                fontSize: compact ? 9.5 : 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
