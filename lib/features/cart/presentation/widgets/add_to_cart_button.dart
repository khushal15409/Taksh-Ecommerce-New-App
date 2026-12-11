import 'package:taksh_e_commerce/features/go_live/presentation/go_live_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/utils/guest_cart_guard.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';

/// A reusable add to cart button widget that shows:
/// - "Add" button when product is not in cart
/// - Quantity controls (- qty +) when product is in cart
///
/// This widget syncs with CartCubit to maintain consistent cart state
/// across all screens (product card, product details, etc.)
class AddToCartButton extends StatelessWidget {
  /// The product variant ID to add to cart
  final int productVariantId;

  /// The product ID (for tracking purposes)
  final int productId;

  /// Size variant of the button: 'small' for product cards, 'large' for product details
  final String size;

  /// Whether this button belongs to quick-delivery flow.
  final bool isQuickDelivery;

  /// Large size only: render the initial "Add to Cart" as an outlined button.
  final bool outlined;

  /// Optional callback when item is added
  final VoidCallback? onAdded;

  /// Optional callback when quantity changes
  final void Function(int qty)? onQuantityChanged;

  const AddToCartButton({
    super.key,
    required this.productVariantId,
    required this.productId,
    this.size = 'small',
    this.isQuickDelivery = false,
    this.outlined = false,
    this.onAdded,
    this.onQuantityChanged,
  });

  String get _deliveryType => isQuickDelivery
      ? CartCubit.deliveryTypeExpress
      : CartCubit.deliveryTypeStandard;

  /// Variants whose "Add" tap is being handled (availability check before the
  /// cart call): their button shows a spinner from the tap on and ignores more taps.
  static final ValueNotifier<Set<String>> _pending = ValueNotifier<Set<String>>(<String>{});

  String get _pendingKey => '$productVariantId|$_deliveryType';

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: _pending,
      builder: (context, pending, _) => _buildForCart(context, pending.contains(_pendingKey)),
    );
  }

  Widget _buildForCart(BuildContext context, bool tapPending) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        // Get current cart and find this item
        final cart = _getCartFromState(state);
        final cartItem = cart?.items
            .where(
              (item) =>
                  item.productVariantId == productVariantId &&
                  CartCubit.matchesDeliveryType(item, _deliveryType),
            )
            .firstOrNull;

        final quantity = cartItem?.qty ?? 0;
        final isLoading = _isOperationInProgress(
          state,
          variantId: productVariantId,
          cartItemId: cartItem?.id,
          deliveryType: _deliveryType,
        );

        if (quantity > 0) {
          return _buildQuantityControls(
            context,
            quantity: quantity,
            cartItemId: cartItem?.id ?? 0,
            isLoading: isLoading,
          );
        }

        return _buildAddButton(context, isLoading: isLoading || tapPending);
      },
    );
  }

  /// Get cart from various state types
  Cart? _getCartFromState(CartState state) {
    if (state is CartLoaded) return state.cart;
    if (state is CartOperationSuccess) return state.cart;
    if (state is CartLoading) return state.previousCart;
    // Handle loading states that preserve cart
    if (state is AddingToCart) return state.currentCart;
    if (state is UpdatingCartItem) return state.currentCart;
    if (state is RemovingFromCart) return state.currentCart;
    return null;
  }

  /// Check if an operation is in progress for THIS specific product/variant
  bool _isOperationInProgress(
    CartState state, {
    int? variantId,
    int? cartItemId,
    required String deliveryType,
  }) {
    if (state is AddingToCart) {
      return state.productVariantId == variantId &&
          state.deliveryType == deliveryType;
    }
    if (state is UpdatingCartItem) {
      return state.cartItemId == cartItemId;
    }
    if (state is RemovingFromCart) {
      return state.cartItemId == cartItemId;
    }
    return false;
  }

  /// Build the initial "Add" button
  Widget _buildAddButton(BuildContext context, {required bool isLoading}) {
    // Round "+" button (compact cards, e.g. cart suggestions).
    if (size == 'icon') {
      return Material(
        color: AppColors.primaryOrange,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isLoading ? null : () => _addToCart(context),
          child: SizedBox(
            width: 28,
            height: 28,
            child: isLoading
                ? const Padding(
                    padding: EdgeInsets.all(7),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.add_rounded, color: Colors.white, size: 18),
          ),
        ),
      );
    }

    final isSmall = size == 'small';

    if (isSmall) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : () => _addToCart(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Add',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
          ),
        ),
      );
    }

    // Large button for product details page
    if (outlined) {
      // Dashboard brand green (HomeDesign.brandGreen).
      final accent = HomeDesign.brandGreen;
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: isLoading ? null : () => _addToCart(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: accent,
            side: BorderSide(color: accent, width: 1.5),
            padding: const EdgeInsets.symmetric(vertical: 10),
            minimumSize: const Size(0, 46),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: accent,
                  ),
                )
              : const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 17),
                      SizedBox(width: 6),
                      Text(
                        'Add to Cart',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : () => _addToCart(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_rounded),
                  SizedBox(width: 8),
                  Text(
                    'Add to Cart',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
      ),
    );
  }

  /// Build quantity controls (- qty +)
  Widget _buildQuantityControls(
    BuildContext context, {
    required int quantity,
    required int cartItemId,
    required bool isLoading,
  }) {
    final isSmall = size != 'large';

    if (isSmall) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildControlButton(
              context,
              icon: quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
              onTap: isLoading
                  ? null
                  : () => _decrementQuantity(context, quantity, cartItemId),
              isSmall: true,
            ),
            Container(
              constraints: const BoxConstraints(minWidth: 24),
              alignment: Alignment.center,
              child: isLoading
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      '$quantity',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
            ),
            _buildControlButton(
              context,
              icon: Icons.add_rounded,
              onTap: isLoading
                  ? null
                  : () => _incrementQuantity(context, quantity, cartItemId),
              isSmall: true,
            ),
          ],
        ),
      );
    }

    // Large quantity controls for product details page
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).primaryColor, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildControlButton(
            context,
            icon: quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            onTap: isLoading
                ? null
                : () => _decrementQuantity(context, quantity, cartItemId),
            isSmall: false,
          ),
          Expanded(
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    )
                  : Text(
                      '$quantity',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
            ),
          ),
          _buildControlButton(
            context,
            icon: Icons.add_rounded,
            onTap: isLoading
                ? null
                : () => _incrementQuantity(context, quantity, cartItemId),
            isSmall: false,
          ),
        ],
      ),
    );
  }

  /// Build individual control button (+ or -)
  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback? onTap,
    required bool isSmall,
  }) {
    if (isSmall) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      );
    }

    return Material(
      color: Theme.of(context).primaryColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, size: 24, color: Colors.white),
        ),
      ),
    );
  }

  /// Add item to cart
  /// Checks if item already exists in cart and updates quantity instead of adding duplicate
  Future<void> _addToCart(BuildContext context) async {
    final key = _pendingKey;
    if (_pending.value.contains(key)) return;
    if (!ensureLoggedInForCart(context)) return;

    // Taken before the check: the button may be rebuilt while it runs.
    final cartCubit = context.read<CartCubit>();
    _pending.value = {..._pending.value, key};
    final bool canBuy;
    try {
      // Go Live: the shop must deliver to the customer's pincode / address.
      canBuy = await GoLiveGuard.ensureCanBuy(context, productId: productId);
    } finally {
      _pending.value = {..._pending.value}..remove(key);
    }
    if (!canBuy) return;

    final cart = _getCartFromState(cartCubit.state);

    // Check if this variant already exists in the cart
    final existingItem = cart?.items
      .where(
        (item) =>
          item.productVariantId == productVariantId &&
          CartCubit.matchesDeliveryType(item, _deliveryType),
      )
        .firstOrNull;

    if (existingItem != null) {
      // Item exists - update quantity instead of adding
      final newQty = existingItem.qty + 1;
      cartCubit.updateItem(
        cartItemId: existingItem.id,
        qty: newQty,
        deliveryType: _deliveryType,
      );
      onQuantityChanged?.call(newQty);
    } else {
      // Item doesn't exist - add new
      cartCubit.addItemToCart(
        productVariantId: productVariantId,
        qty: 1,
        deliveryType: _deliveryType,
      );
      onAdded?.call();
      onQuantityChanged?.call(1);
    }
  }

  /// Increment quantity
  void _incrementQuantity(
    BuildContext context,
    int currentQty,
    int cartItemId,
  ) {
    final newQty = currentQty + 1;
    context.read<CartCubit>().updateItem(
      cartItemId: cartItemId,
      qty: newQty,
      deliveryType: _deliveryType,
    );
    onQuantityChanged?.call(newQty);
  }

  /// Decrement quantity (removes item if qty becomes 0)
  void _decrementQuantity(
    BuildContext context,
    int currentQty,
    int cartItemId,
  ) {
    if (currentQty <= 1) {
      context.read<CartCubit>().removeItem(
        cartItemId,
        deliveryType: _deliveryType,
      );
      onQuantityChanged?.call(0);
    } else {
      final newQty = currentQty - 1;
      context.read<CartCubit>().updateItem(
        cartItemId: cartItemId,
        qty: newQty,
        deliveryType: _deliveryType,
      );
      onQuantityChanged?.call(newQty);
    }
  }
}
