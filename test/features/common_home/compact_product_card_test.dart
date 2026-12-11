import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_state.dart';
import 'package:taksh_e_commerce/features/cart/presentation/widgets/product_add_to_cart_button.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/delivery_tag.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/cubit/wishlist_state.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

class _MockCart extends MockCubit<CartState> implements CartCubit {}

class _MockWishlist extends MockCubit<WishlistState> implements WishlistCubit {}

ProductModel _product({String? label, bool quick = false}) => ProductModel.fromJson({
      'id': 7,
      'name': 'Fresh farm tomatoes, a long product name',
      'price': 40,
      'original_price': 55,
      'is_express_30': quick,
      'delivery_type': quick ? '30_min' : 'normal',
      if (label != null) 'delivery_label': label,
    });

Future<void> _pump(WidgetTester tester, ProductModel product, double width) async {
  final cart = _MockCart();
  whenListen(cart, const Stream<CartState>.empty(), initialState: const CartInitial());
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<CartCubit>.value(
      value: cart,
      child: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            height: CompactProductCard.heightFor(width),
            child: CompactProductCard(product: product),
          ),
        ),
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    final wishlist = _MockWishlist();
    whenListen(wishlist, const Stream<WishlistState>.empty(), initialState: const WishlistInitial());
    when(() => wishlist.isWishlisted(any())).thenReturn(false);
    if (!getIt.isRegistered<WishlistCubit>()) getIt.registerSingleton<WishlistCubit>(wishlist);
  });

  for (final width in [80.0, 100.0, 130.0]) {
    for (final label in ['15 min', '2 days', null]) {
      testWidgets('"+" sits bottom right, on the delivery tag row ($label, $width)', (tester) async {
        await _pump(tester, _product(label: label, quick: label == '15 min'), width);
        expect(tester.takeException(), isNull);

        final card = tester.getRect(find.byType(CompactProductCard));
        final button = tester.getRect(find.byType(ProductAddToCartButton));
        // Bottom right corner of the card, under the price.
        expect(button.right, closeTo(card.right - 4, 1.5));
        expect(button.bottom, lessThanOrEqualTo(card.bottom - 3));
        expect(button.top, greaterThanOrEqualTo(card.bottom - 4 - CompactProductCard.actionRowHeight - 1.5));

        if (label != null) {
          final tag = tester.getRect(find.byType(DeliveryTag));
          // Same row: vertically centred together, tag left of the button.
          expect(tag.center.dy, closeTo(button.center.dy, 1.5));
          expect(tag.right, lessThanOrEqualTo(button.left));
          expect(find.textContaining(label), findsOneWidget);
        } else {
          expect(find.byType(DeliveryTag), findsNothing);
        }
      });
    }
  }
}
