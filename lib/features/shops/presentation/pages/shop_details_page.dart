import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';
import 'package:taksh_e_commerce/features/go_live/presentation/try_another_pincode_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/categories/presentation/widgets/category_product_card.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';
import 'package:taksh_e_commerce/features/shops/presentation/pages/shop_products_page.dart';
import 'package:taksh_e_commerce/features/shops/presentation/widgets/shop_widgets.dart';

/// One shop: cover, logo, rating, its categories and a few products.
class ShopDetailsPage extends StatefulWidget {
  final int shopId;

  const ShopDetailsPage({super.key, required this.shopId});

  @override
  State<ShopDetailsPage> createState() => _ShopDetailsPageState();
}

class _ShopDetailsPageState extends State<ShopDetailsPage> {
  final _api = ShopsApi();
  Shop? _shop;
  List<Product> _products = const [];
  bool _loading = true;
  String? _error;
  int _tab = 0; // 0 products, 1 categories, 2 about

  // Go Live: does this shop deliver to the customer's pincode / address?
  GoLiveAnswer? _availability;
  int _availabilityRequest = 0;

  Future<void> _checkAvailability() async {
    final ctx = DeliveryContext.instance;
    final pincode = ctx.pincode;
    final addressId = pincode == null ? ctx.serverAddressId : null;
    if (pincode == null && addressId == null) {
      if (mounted) setState(() => _availability = null);
      return;
    }
    final request = ++_availabilityRequest;
    try {
      final answer = await GoLiveApi.shared.checkVendor(
        widget.shopId,
        pincode: pincode,
        addressId: addressId,
      );
      if (!mounted || request != _availabilityRequest) return;
      setState(() => _availability = answer);
    } on GoLiveException {
      // Informational on this page: adding to the cart checks again and stops if it cannot.
      if (!mounted || request != _availabilityRequest) return;
      setState(() => _availability = null);
    }
  }

  Future<void> _tryAnotherPincode() async {
    final pincode = await TryAnotherPincodeSheet.show(context, vendorId: widget.shopId);
    if (pincode == null || !mounted) return;
    DeliveryContext.instance.overridePincode(pincode);
    _checkAvailability();
  }

  Widget _availabilityBanner() {
    final a = _availability;
    if (a == null || a.available || a.notDeployed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFFC62828)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    a.message.isNotEmpty ? a.message : 'This shop does not deliver to your location.',
                    style: const TextStyle(fontSize: 12.5, color: Color(0xFFC62828), height: 1.3),
                  ),
                ),
              ],
            ),
            if (a.isLocationProblem)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _tryAnotherPincode,
                  child: const Text('Try another pincode'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final shop = await _api.getShop(widget.shopId);
      List<Product> products = const [];
      try {
        products = (await _api.getShopProducts(widget.shopId, limit: 6)).products;
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _shop = shop;
        _products = products;
        _loading = false;
      });
      _checkAvailability();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load this shop.';
        _loading = false;
      });
    }
  }

  void _openProducts({int? categoryId}) {
    final s = _shop;
    if (s == null) return;
    context.push(
      AppRoutes.shopProducts(s.id),
      extra: ShopProductsArgs(
        shopName: s.name,
        categories: s.categoryList,
        categoryId: categoryId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kShopAccent))
          : _error != null || _shop == null
              ? _errorView()
              : _content(_shop!),
    );
  }

  Widget _errorView() => SafeArea(
        child: Column(
          children: [
            const Align(alignment: Alignment.centerLeft, child: ShopBackButton()),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error ?? 'Shop not found'),
                    const SizedBox(height: 12),
                    FilledButton(
                      style:
                          FilledButton.styleFrom(backgroundColor: kShopAccent),
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _content(Shop shop) {
    return RefreshIndicator(
      color: kShopAccent,
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _hero(shop),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: _info(shop),
          ),
          _availabilityBanner(),
          _tabs(),
          if (_tab == 0) _topProducts(shop),
          if (_tab == 1) _categories(shop),
          if (_tab == 2) _about(shop),
          _trustRow(),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _hero(Shop shop) {
    return SizedBox(
      height: 250,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            bottom: 36,
            child: ShopImage(url: shop.coverUrl ?? shop.logoUrl),
          ),
          Positioned.fill(
            bottom: 36,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.35), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: Row(
                children: [
                  _roundBtn(Icons.arrow_back_rounded,
                      () => context.canPop() ? context.pop() : context.go(AppRoutes.home)),
                  const Spacer(),
                  _roundBtn(Icons.favorite_border_rounded,
                      () => context.push(AppRoutes.wishlist)),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 0,
            child: ShopLogo(shop: shop, size: 78),
          ),
        ],
      ),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22),
        ),
      );

  Widget _info(Shop shop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(shop.name,
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.verified_rounded,
                size: 22, color: Color(0xFF1E88E5)),
          ],
        ),
        if (shop.tagline.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(shop.categories.take(3).join(' • '),
                style: const TextStyle(fontSize: 13.5, color: Colors.black54)),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            RatingChip(rating: shop.rating, reviews: shop.reviewsCount, size: 14),
            if (shop.location != null) ...[
              const SizedBox(width: 14),
              const Icon(Icons.location_on_outlined,
                  size: 17, color: Colors.black54),
              const SizedBox(width: 2),
              Flexible(
                child: Text(shop.location!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 13, color: Colors.black87)),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kShopAccent,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _openProducts(),
                icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                label: Text('View ${shop.productsCount} Products'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tabs() {
    const labels = ['Products', 'Categories', 'About'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Colors.black.withOpacity(0.08)),
          ),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _tab = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: _tab == i ? kShopAccent : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: _tab == i ? FontWeight.w800 : FontWeight.w600,
                        color: _tab == i ? kShopAccentDark : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _about(Shop shop) {
    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: kShopAccent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.black54)),
                    Text(value,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Column(
          children: [
            row(Icons.storefront_rounded, 'Shop', shop.name),
            if (shop.location != null)
              row(Icons.location_on_outlined, 'Location', shop.location!),
            if (shop.categories.isNotEmpty)
              row(Icons.category_outlined, 'Sells', shop.categories.join(', ')),
            row(Icons.inventory_2_outlined, 'Products', '${shop.productsCount}'),
          ],
        ),
      ),
    );
  }

  Widget _trustRow() {
    const items = [
      (Icons.verified_user_outlined, 'Genuine\nProducts'),
      (Icons.local_shipping_outlined, 'Fast\nDelivery'),
      (Icons.assignment_return_outlined, 'Easy\nReturns'),
      (Icons.support_agent_rounded, 'Customer\nSupport'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            for (final it in items)
              Expanded(
                child: Column(
                  children: [
                    Icon(it.$1, color: kShopAccent, size: 24),
                    const SizedBox(height: 4),
                    Text(it.$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 10.5,
                            height: 1.2,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _categories(Shop shop) {
    if (shop.categoryList.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('No categories yet')),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final c in shop.categoryList)
            GestureDetector(
              onTap: () => _openProducts(categoryId: c.id),
              child: Container(
                width: (MediaQuery.of(context).size.width - 32 - 20) / 3,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black.withOpacity(0.05)),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: ShopImage(
                        url: c.imageUrl,
                        width: 64,
                        height: 64,
                        fallback: Container(
                          width: 64,
                          height: 64,
                          color: kShopAccentSoft,
                          child: Icon(ShopCategoryTile.iconFor(c.name),
                              size: 30, color: kShopAccent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(c.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                    Text('${c.count} items',
                        style: const TextStyle(
                            fontSize: 10.5, color: Colors.black54)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _topProducts(Shop shop) {
    if (_products.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Products',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                ),
                GestureDetector(
                  onTap: () => _openProducts(),
                  child: const Text('View All  →',
                      style: TextStyle(
                          color: kShopAccentDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 214,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _products.length,
            itemBuilder: (_, i) => CategoryProductCard(
              product: _products[i],
              showDeliveryTime: false,
            ),
          ),
        ],
      ),
    );
  }
}
