import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/extra_charge.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_state.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/item_selector_card.dart';

/// Page for selecting items from cart to checkout
class SelectItemsPage extends StatelessWidget {
  final List<CartItem> cartItems;
  final List<ExtraCharge> extraCharges;

  const SelectItemsPage({
    super.key,
    required this.cartItems,
    this.extraCharges = const [],
  });

  @override
  Widget build(BuildContext context) {
    // Initialize with all items selected by default
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cartItems.isNotEmpty) {
        context.read<CheckoutBloc>().add(
          SelectCheckoutItemsEvent(
            cartItems: cartItems,
            selectedItemIds: cartItems.map((item) => item.id).toList(),
            extraCharges: extraCharges,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, const Color(0xFFF4F7F4)),
      appBar: AppBar(
        title: Text(
          'Select Items',
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: HomeDesign.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          BlocBuilder<CheckoutBloc, CheckoutState>(
            builder: (context, state) {
              if (state is ItemsSelectionLoaded) {
                final allSelected =
                    state.selectedItems.itemIds.length == state.allItems.length;
                return TextButton(
                  onPressed: () {
                    if (allSelected) {
                      context.read<CheckoutBloc>().add(
                        const DeselectAllItemsEvent(),
                      );
                    } else {
                      context.read<CheckoutBloc>().add(
                        const SelectAllItemsEvent(),
                      );
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: HomeDesign.brandGreen,
                  ),
                  child: Text(
                    allSelected ? 'Deselect All' : 'Select All',
                    style: HomeDesign.viewAll,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: AppBackground.scaffold(context, const Color(0xFFF4F7F4)),
        ),
        child: BlocBuilder<CheckoutBloc, CheckoutState>(
          builder: (context, state) {
            if (state is ItemsSelectionLoaded) {
              if (state.allItems.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: HomeDesign.brandGreenSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          size: 34,
                          color: HomeDesign.brandGreen,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text('No items in cart', style: HomeDesign.headerStrong),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                      itemCount: state.allItems.length,
                      itemBuilder: (context, index) {
                        final item = state.allItems[index];
                        final isSelected = state.selectedItems.itemIds.contains(
                          item.id,
                        );

                        return ItemSelectorCard(
                          item: item,
                          isSelected: isSelected,
                          onChanged: (selected) {
                            context.read<CheckoutBloc>().add(
                              ToggleItemSelectionEvent(item.id),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  _buildBottomBar(context, state),
                ],
              );
            }

            return Center(
              child: CircularProgressIndicator(color: HomeDesign.brandGreen),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, ItemsSelectionLoaded state) {
    final hasSelection = state.selectedItems.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.selectedItems.items.length} items selected',
                        style: HomeDesign.caption.copyWith(fontSize: 12.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${state.selectedItems.subtotal.toStringAsFixed(2)}',
                        style: HomeDesign.price.copyWith(fontSize: 20),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: hasSelection
                      ? () {
                          // Pass selected items to checkout page
                          context.push(
                            AppRoutes.checkout,
                            extra: state.selectedItems,
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        HomeDesign.brandGreen.withOpacity(0.45),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
