import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/delivery_option.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_section_card.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Widget for selecting delivery options.
///
/// Shows only two options: Standard Delivery (1 day) and Express Delivery (30 min).
///
/// Behaviour:
/// - If the cart has a mix of express + standard items → both options are
///   shown as informational tiles (no radio selection); the delivery type is
///   forced to Standard Delivery and a banner explains why.
/// - If a particular delivery type is unavailable for the selected address
///   pincode, that tile is hidden entirely.
/// - If only one type is available and the cart is homogeneous, a single
///   tile is shown (pre-selected, no radio interaction needed).
class DeliveryOptionsWidget extends StatelessWidget {
  const DeliveryOptionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) {
        return current is CheckoutInitial ||
            current is DeliveryOptionsLoading ||
            current is DeliveryOptionsLoaded ||
            current is CheckoutCalculated;
      },
      builder: (context, state) {
        if (state is DeliveryOptionsLoading) {
          return Container(
            width: double.infinity,
            decoration: checkoutCardDecoration(),
            padding: const EdgeInsets.all(20),
            child: const Center(
              child: CircularProgressIndicator(color: HomeDesign.brandGreen),
            ),
          );
        }

        List<DeliveryOption> options = [];
        DeliveryOption? selectedOption;
        bool isForced = false;

        if (state is DeliveryOptionsLoaded) {
          options = state.options;
          selectedOption = state.selectedOption;
          isForced = state.isDeliveryTypeForced;
        } else if (state is CheckoutCalculated) {
          final bloc = context.read<CheckoutBloc>();
          selectedOption = bloc.selectedDeliveryOption;
          options = bloc.currentDeliveryOptions;
          isForced = bloc.cartDeliveryMode == CartDeliveryMode.mixed;
        }

        if (options.isEmpty) return const SizedBox.shrink();

        // Only show options that are available.
        final visibleOptions = options.where((o) => o.isAvailable).toList();

        if (visibleOptions.isEmpty) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          decoration: checkoutCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckoutSectionTitle(
                icon: Icons.local_shipping_rounded,
                title: AppLocalizations.of(context)!.deliveryType,
              ),
              const Divider(height: 1, color: HomeDesign.line),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mixed-cart banner: inform user that delivery type is fixed.
                if (isForced) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E8),
                      border: Border.all(
                        color: HomeDesign.orange.withOpacity(0.25),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: HomeDesign.orangeDark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your cart has items with different delivery types. '
                            'Standard Delivery has been selected automatically.',
                            style: HomeDesign.caption.copyWith(
                              color: HomeDesign.inkSoft,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                ...visibleOptions.map((option) {
                  final isSelected = selectedOption?.type == option.type;
                  return _DeliveryOptionTile(
                    option: option,
                    isSelected: isSelected,
                    isInteractive: !isForced,
                    onSelect: isForced
                        ? null
                        : () {
                            context.read<CheckoutBloc>().add(
                              SelectDeliveryOptionEvent(option),
                            );
                          },
                  );
                }),
                // Quick is blocked until the server confirms the address:
                // explain why (server message when there is one).
                if (!(selectedOption?.isExpress ?? false) &&
                    context.read<CheckoutBloc>().isStandardBlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F1),
                      border: Border.all(
                        color: HomeDesign.discountRed.withOpacity(0.2),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: HomeDesign.discountRed,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.read<CheckoutBloc>().standardBlockMessage ??
                                '',
                            style: HomeDesign.caption.copyWith(
                              color: HomeDesign.discountRed,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if ((selectedOption?.isExpress ?? false) &&
                    context.read<CheckoutBloc>().isQuickBlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F1),
                      border: Border.all(
                        color: HomeDesign.discountRed.withOpacity(0.2),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: HomeDesign.discountRed,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.read<CheckoutBloc>().quickBlockMessage ??
                                AppLocalizations.of(
                                  context,
                                )!.quickCheckoutUnavailable,
                            style: HomeDesign.caption.copyWith(
                              color: HomeDesign.discountRed,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
            ],
          ),
        );
      },
    );
  }
}

class _DeliveryOptionTile extends StatelessWidget {
  final DeliveryOption option;
  final bool isSelected;

  /// When false the tile is rendered as informational (no tap, greyed radio).
  final bool isInteractive;
  final VoidCallback? onSelect;

  const _DeliveryOptionTile({
    required this.option,
    required this.isSelected,
    required this.isInteractive,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
      color: Colors.transparent,
      child: InkWell(
      onTap: isInteractive ? onSelect : null,
      borderRadius: HomeDesign.tileRadius,
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 10, 12, 10),
        decoration: checkoutOptionDecoration(selected: isSelected),
        child: Row(
          children: [
            Radio<bool>(
              value: true,
              groupValue: isSelected,
              onChanged: isInteractive ? (_) => onSelect?.call() : null,
              activeColor: HomeDesign.brandGreen,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          option.displayName,
                          style: HomeDesign.productName.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? HomeDesign.brandGreenDark
                                : HomeDesign.ink,
                          ),
                        ),
                      ),
                      if (option.isExpress) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: HomeDesign.orange,
                            borderRadius: BorderRadius.circular(
                              HomeDesign.radiusPill,
                            ),
                          ),
                          child: Text(
                            'FAST',
                            style: HomeDesign.badge,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: HomeDesign.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                        // No real ETA exists for Quick delivery: no promise.
                        option.isExpress
                            ? AppLocalizations.of(context)!.quickDeliveryNearbyStore
                            : 'Delivery in ${option.estimatedTime}',
                        style: HomeDesign.caption.copyWith(fontSize: 12),
                      ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              option.charges == 0
                  ? 'FREE'
                  : '+₹${option.chargesInRupees.toStringAsFixed(0)}',
              style: HomeDesign.productName.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: option.charges == 0
                    ? HomeDesign.brandGreen
                    : HomeDesign.orangeDark,
              ),
            ),
          ],
        ),
      ),
      ),
      ),
    );
  }
}
