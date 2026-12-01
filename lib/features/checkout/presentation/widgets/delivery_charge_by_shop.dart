import 'package:flutter/material.dart';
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.estimated ? 'Delivery charge (estimate)' : 'Delivery charge by shop',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          for (final s in q.shops)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.distanceKm == null
                          ? s.shopName
                          : '${s.shopName} · ${s.distanceKm!.toStringAsFixed(1)} km',
                      style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                    ),
                  ),
                  Text('₹${s.amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
