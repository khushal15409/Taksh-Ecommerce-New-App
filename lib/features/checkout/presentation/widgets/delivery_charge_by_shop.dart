import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/features/checkout/data/delivery_charge_api.dart';

/// Under the bill: the delivery charge shop by shop, with the distance, as the server quoted it
/// for the chosen address. It only shows what the server says; the totals above are not touched.
/// Shows nothing when the charge is off, there is no quote, or the quote cannot be had.
class DeliveryChargeByShop extends StatefulWidget {
  final String deliveryType;
  final String? addressId;

  const DeliveryChargeByShop({
    super.key,
    required this.deliveryType,
    required this.addressId,
  });

  @override
  State<DeliveryChargeByShop> createState() => _DeliveryChargeByShopState();
}

class _DeliveryChargeByShopState extends State<DeliveryChargeByShop> {
  DeliveryChargeQuote? _quote;
  String? _loadedKey;
  int _request = 0;

  String get _key => '${widget.deliveryType}|${widget.addressId}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant DeliveryChargeByShop old) {
    super.didUpdateWidget(old);
    if (_key != _loadedKey) _load();
  }

  Future<void> _load() async {
    final key = _key;
    _loadedKey = key;
    final request = ++_request;
    final addressId = int.tryParse(widget.addressId ?? '');
    final ctx = DeliveryContext.instance;
    final quote = await DeliveryChargeApi().quote(
      deliveryType: widget.deliveryType,
      addressId: addressId ?? ctx.serverAddressId,
    );
    // The address changed while waiting: this answer is for an older choice.
    if (!mounted || request != _request) return;
    setState(() => _quote = quote);
  }

  @override
  Widget build(BuildContext context) {
    final q = _quote;
    if (q == null || !q.hasCharge || q.shops.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: HomeDesign.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  size: 15,
                  color: HomeDesign.brandGreen,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  q.estimated ? 'Delivery charge (estimate)' : 'Delivery charge by shop',
                  style: HomeDesign.productName.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < q.shops.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                border: i == q.shops.length - 1
                    ? null
                    : const Border(bottom: BorderSide(color: HomeDesign.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      q.shops[i].distanceKm == null
                          ? q.shops[i].shopName
                          : '${q.shops[i].shopName} · ${q.shops[i].distanceKm!.toStringAsFixed(1)} km',
                      style: HomeDesign.caption.copyWith(
                        fontSize: 12,
                        color: HomeDesign.inkSoft,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '₹${q.shops[i].amount.toStringAsFixed(2)}',
                    style: HomeDesign.productName.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
