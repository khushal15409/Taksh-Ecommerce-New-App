import 'package:taksh_e_commerce/core/utils/delivery_charge_line.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_section_card.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/extra_charge.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/price_breakdown.dart';

/// Widget for displaying price breakdown
class PriceBreakdownWidget extends StatelessWidget {
  final PriceBreakdown priceBreakdown;
  final List<ExtraCharge> extraCharges;

  /// The delivery charge is only an estimate (no chosen address yet).
  final bool deliveryEstimated;

  const PriceBreakdownWidget({
    super.key,
    required this.priceBreakdown,
    this.extraCharges = const [],
    this.deliveryEstimated = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: checkoutCardDecoration(),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckoutSectionTitle(
          icon: Icons.receipt_long_rounded,
          title: AppLocalizations.of(context)!.priceDetails,
        ),
        const Divider(height: 1, color: HomeDesign.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: Column(
            children: [
              _buildPriceRow(
                context,
                'Item Total',
                priceBreakdown.itemTotalInRupees,
                isRegular: true,
              ),
              // When the server's lines carry a delivery charge, that line is the charge: no
              // generic "FREE" row next to it.
              if (!hasDeliveryChargeLine(extraCharges))
                _buildPriceRow(
                  context,
                  'Delivery Charges',
                  priceBreakdown.deliveryChargesInRupees,
                  isRegular: true,
                  isFree: priceBreakdown.deliveryCharges == 0,
                ),
              for (final charge in extraCharges)
                _buildPriceRow(
                  context,
                  charge.label,
                  charge.amount.toDouble(),
                  isRegular: true,
                  isDiscount: charge.isDiscount,
                ),
              // the coupon line above already is this discount; show the generic row only without it
              if (priceBreakdown.discount > 0 &&
                  !extraCharges.any((charge) => charge.isDiscount))
                _buildPriceRow(
                  context,
                  'Discount',
                  -priceBreakdown.discountInRupees,
                  isRegular: true,
                  isDiscount: true,
                ),
              if (deliveryEstimated) const EstimatedDeliveryNote(),
              const SizedBox(height: 12),
              _buildPriceRow(
                context,
                'Grand Total',
                priceBreakdown.grandTotalInRupees,
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildPriceRow(
    BuildContext context,
    String label,
    double amount, {
    bool isRegular = false,
    bool isTotal = false,
    bool isFree = false,
    bool isDiscount = false,
  }) {
    // Regular rows form a table with thin dividers; the total sits in a soft green band.
    return Container(
      padding: isTotal
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 11)
          : const EdgeInsets.symmetric(vertical: 10),
      decoration: isTotal
          ? BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              borderRadius: BorderRadius.circular(12),
            )
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: HomeDesign.line)),
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              style: isTotal
                  ? HomeDesign.headerStrong.copyWith(fontSize: 15)
                  : HomeDesign.body,
            ),
          ),
          const SizedBox(width: 16),
          if (isFree)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: HomeDesign.quickTagBg,
                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              ),
              child: Text(
                'FREE',
                style: HomeDesign.tag.copyWith(fontSize: 11),
              ),
            )
          else
            Text(
              '${isDiscount ? '-' : ''}₹${amount.abs().toStringAsFixed(2)}',
              style: isTotal
                  ? HomeDesign.price.copyWith(
                      fontSize: 18,
                      color: HomeDesign.brandGreen,
                    )
                  : HomeDesign.productName.copyWith(
                      fontSize: 13.5,
                      color: isDiscount ? HomeDesign.brandGreen : HomeDesign.ink,
                      fontWeight:
                          isDiscount ? FontWeight.w800 : FontWeight.w700,
                    ),
            ),
        ],
      ),
    );
  }
}
