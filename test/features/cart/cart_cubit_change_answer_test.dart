import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/utils/secure_store.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart_item.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/add_to_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/apply_coupon.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/clear_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/get_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/remove_coupon.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/usecases/update_cart_item.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';

class _GetCart extends Mock implements GetCart {}

class _AddToCart extends Mock implements AddToCart {}

class _UpdateCartItem extends Mock implements UpdateCartItem {}

class _RemoveFromCart extends Mock implements RemoveFromCart {}

class _ClearCart extends Mock implements ClearCart {}

class _ApplyCoupon extends Mock implements ApplyCoupon {}

class _RemoveCoupon extends Mock implements RemoveCoupon {}

class _SecureStore extends Mock implements SecureStore {}

CartItem _line({int id = 1, int variant = 10, int qty = 1}) => CartItem(
      id: id,
      productVariantId: variant,
      productName: 'Tea',
      sku: 'T-1',
      price: '50',
      qty: qty,
      total: 50.0 * qty,
    );

Cart _cart(List<CartItem> items) =>
    Cart(items: items, total: items.fold(0, (s, i) => s + i.total));

/// After a cart change the cart is taken from the change's own answer (the server sends
/// the whole bucket there): no second GET cart, which made every "+" tap twice as slow.
/// An answer that does not contain the change still falls back to fetching the cart.
void main() {
  setUpAll(() {
    registerFallbackValue(const GetCartParams());
    registerFallbackValue(const AddToCartParams(productVariantId: 0, qty: 1));
    registerFallbackValue(const UpdateCartItemParams(cartItemId: 0, qty: 1));
    registerFallbackValue(const RemoveFromCartParams(itemId: 0));
  });

  late _GetCart getCart;
  late _AddToCart addToCart;
  late _UpdateCartItem updateCartItem;
  late _RemoveFromCart removeFromCart;
  late CartCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    getCart = _GetCart();
    addToCart = _AddToCart();
    updateCartItem = _UpdateCartItem();
    removeFromCart = _RemoveFromCart();
    final secureStore = _SecureStore();
    when(() => secureStore.saveGuestToken(any())).thenAnswer((_) async {});
    when(() => secureStore.getToken()).thenAnswer((_) async => null);

    cubit = CartCubit(
      getCart: getCart,
      addToCart: addToCart,
      updateCartItem: updateCartItem,
      removeFromCart: removeFromCart,
      clearCart: _ClearCart(),
      applyCoupon: _ApplyCoupon(),
      removeCoupon: _RemoveCoupon(),
      secureStore: secureStore,
      sharedPreferences: prefs,
    );
  });

  tearDown(() => cubit.close());

  test('add: the answer is the cart, no GET cart', () async {
    when(() => addToCart(any())).thenAnswer((_) async => Right(_cart([_line()])));

    await cubit.addItemToCart(productVariantId: 10, qty: 1, deliveryType: 'normal');

    verifyNever(() => getCart(any()));
    expect(cubit.state, isA<CartLoaded>());
    expect(cubit.standardCart.items.single.productVariantId, 10);
    expect(cubit.lastKnownCart!.items.single.qty, 1);
  });

  test('add: an answer without the added product falls back to GET cart', () async {
    when(() => addToCart(any())).thenAnswer((_) async => Right(Cart.empty()));
    when(() => getCart(any())).thenAnswer((_) async => Right(_cart([_line()])));

    await cubit.addItemToCart(productVariantId: 10, qty: 1, deliveryType: 'normal');

    verify(() => getCart(any())).called(1);
    expect(cubit.standardCart.items.single.productVariantId, 10);
  });

  test('update: the answer with the new quantity is used as is', () async {
    when(() => addToCart(any())).thenAnswer((_) async => Right(_cart([_line()])));
    await cubit.addItemToCart(productVariantId: 10, qty: 1, deliveryType: 'normal');
    when(() => updateCartItem(any()))
        .thenAnswer((_) async => Right(_cart([_line(qty: 3)])));

    await cubit.updateItem(cartItemId: 1, qty: 3);

    verifyNever(() => getCart(any()));
    expect(cubit.standardCart.items.single.qty, 3);
  });

  test('update: a stale quantity in the answer falls back to GET cart', () async {
    when(() => addToCart(any())).thenAnswer((_) async => Right(_cart([_line()])));
    await cubit.addItemToCart(productVariantId: 10, qty: 1, deliveryType: 'normal');
    when(() => updateCartItem(any()))
        .thenAnswer((_) async => Right(_cart([_line(qty: 1)])));
    when(() => getCart(any())).thenAnswer((_) async => Right(_cart([_line(qty: 3)])));

    await cubit.updateItem(cartItemId: 1, qty: 3);

    verify(() => getCart(any())).called(1);
    expect(cubit.standardCart.items.single.qty, 3);
  });

  test('remove: a non-empty answer without the line is used as is', () async {
    when(() => addToCart(any())).thenAnswer(
        (_) async => Right(_cart([_line(), _line(id: 2, variant: 20)])));
    await cubit.addItemToCart(productVariantId: 10, qty: 1, deliveryType: 'normal');
    when(() => removeFromCart(any()))
        .thenAnswer((_) async => Right(_cart([_line(id: 2, variant: 20)])));

    await cubit.removeItem(1);

    verifyNever(() => getCart(any()));
    expect(cubit.standardCart.items.single.id, 2);
  });

  test('remove: an empty answer is confirmed with GET cart', () async {
    when(() => addToCart(any())).thenAnswer((_) async => Right(_cart([_line()])));
    await cubit.addItemToCart(productVariantId: 10, qty: 1, deliveryType: 'normal');
    when(() => removeFromCart(any())).thenAnswer((_) async => Right(Cart.empty()));
    when(() => getCart(any())).thenAnswer((_) async => Right(Cart.empty()));

    await cubit.removeItem(1);

    verify(() => getCart(any())).called(1);
    expect(cubit.standardCart.items, isEmpty);
  });
}
