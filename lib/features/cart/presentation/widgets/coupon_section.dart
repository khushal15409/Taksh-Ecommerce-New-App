import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/money_format.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/cart.dart';
import 'package:taksh_e_commerce/features/cart/domain/entities/extra_charge.dart';
import 'package:taksh_e_commerce/features/cart/presentation/cubit/cart_cubit.dart';

/// Coupon entry for the cart bill. The server decides whether a coupon is valid and what
/// it takes off: this widget only sends the code and shows the cart that comes back
/// (the coupon line and the new total are part of it). A coupon stays on the cart, so it
/// is still applied when the customer goes on to checkout.
class CouponSection extends StatefulWidget {
  const CouponSection({
    super.key,
    required this.cart,
    required this.deliveryType,
  });

  final Cart cart;

  /// 'normal' or '30_min' - the bucket whose total the coupon is judged on.
  final String deliveryType;

  @override
  State<CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends State<CouponSection> {
  final TextEditingController _controller = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The coupon line of the cart, when a coupon is applied (type `coupon`).
  ExtraCharge? get _applied {
    for (final charge in widget.cart.extraCharges) {
      if (charge.type == 'coupon') return charge;
    }
    return null;
  }

  Future<void> _apply() async {
    final code = _controller.text.trim();
    if (_busy) return;
    if (code.isEmpty) {
      setState(() => _error = 'Enter a coupon code');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final message = await context.read<CartCubit>().applyCoupon(
      code,
      deliveryType: widget.deliveryType,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
      if (message == null) _controller.clear();
    });
  }

  Future<void> _remove() async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final message = await context.read<CartCubit>().removeCoupon(
      deliveryType: widget.deliveryType,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final applied = _applied;

    if (applied != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: HomeDesign.searchBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_offer_rounded,
                size: 16,
                color: HomeDesign.brandGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${applied.label} - you save ₹${formatRupees(applied.amount.abs())}',
                  style: HomeDesign.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: HomeDesign.brandGreenDark,
                  ),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _remove,
                style: TextButton.styleFrom(
                  foregroundColor: HomeDesign.discountRed,
                  textStyle: HomeDesign.viewAll.copyWith(fontSize: 13),
                ),
                child: Text(_busy ? '...' : 'Remove'),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _apply(),
                  cursorColor: HomeDesign.brandGreen,
                  style: HomeDesign.productName.copyWith(fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFF7FAF7),
                    hintText: 'Have a coupon code?',
                    hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.local_offer_rounded,
                      size: 18,
                      color: HomeDesign.brandGreen,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: HomeDesign.line),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: HomeDesign.line),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(
                        color: HomeDesign.brandGreen,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _busy ? null : _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: HomeDesign.brandGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: HomeDesign.brandGreenSoft,
                  elevation: 0,
                  minimumSize: const Size(76, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: HomeDesign.headerStrong.copyWith(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: HomeDesign.brandGreen,
                        ),
                      )
                    : const Text('Apply'),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _error!,
                style: HomeDesign.caption.copyWith(
                  fontSize: 12,
                  color: HomeDesign.discountRed,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
