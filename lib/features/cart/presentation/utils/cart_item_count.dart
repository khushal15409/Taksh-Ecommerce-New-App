import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';

/// Items in the cart for a badge, from whichever [CartState] currently holds a
/// cart (loaded, adding, updating, ...), so the badge never flickers to 0
/// during an operation.
int cartItemCountOf(CartState state) {
  return switch (state) {
    CartLoaded(:final cart) => cart.totalItems,
    CartOperationSuccess(:final cart) => cart.totalItems,
    AddingToCart(:final currentCart) => currentCart?.totalItems ?? 0,
    UpdatingCartItem(:final currentCart) => currentCart?.totalItems ?? 0,
    RemovingFromCart(:final currentCart) => currentCart?.totalItems ?? 0,
    CartLoading(:final previousCart) => previousCart?.totalItems ?? 0,
    _ => 0,
  };
}
