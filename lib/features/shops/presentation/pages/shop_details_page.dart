import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';
import 'package:taksh_e_commerce/features/go_live/presentation/try_another_pincode_sheet.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/home_navigation.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';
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
  List<ProductModel> _products = const [];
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
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: HomeDesign.tileRadius,
          border: Border.all(color: const Color(0xFFFFCDD2)),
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
    // Another address chosen (or a pincode typed): check again whether this
    // shop delivers there, so the "does not deliver" banner stays right.
    DeliveryContext.instance.addListener(_onDeliveryPlace);
    _load();
  }

  void _onDeliveryPlace() {
    if (mounted && _shop != null) _checkAvailability();
  }

  @override
  void dispose() {
    DeliveryContext.instance.removeListener(_onDeliveryPlace);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // The customer's place: the count, categories and products below are what
      // can be ordered there, the same as the shop's full product list.
      var location = CatalogLocation.none;
      try {
        location = readCatalogLocation(context).location;
      } catch (_) {} // location blocs not reachable here
      final shop = await _api.getShop(widget.shopId, location: location);
      List<ProductModel> products = const [];
      try {
        final page = await getIt<GetCommonProducts>()(location, vendorId: widget.shopId, limit: 6);
        products = page.fold((_) => const <ProductModel>[], (p) => p.products);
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
      backgroundColor: AppBackground.scaffold(context, kShopsPageBg),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen))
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
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.storefront_outlined,
                          size: 34, color: HomeDesign.brandGreen),
                    ),
                    const SizedBox(height: 14),
                    Text(_error ?? 'Shop not found',
                        textAlign: TextAlign.center, style: HomeDesign.body),
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: HomeDesign.brandGreen,
                        elevation: 0,
                        minimumSize: const Size(140, 48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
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
      color: HomeDesign.brandGreen,
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header shadow card: banner, logo and the shop's info.
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: HomeDesign.cardRadius,
                  border: Border.all(color: HomeDesign.line),
                  boxShadow: kShopsCardShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(shop),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: _info(shop),
                    ),
                  ],
                ),
              ),
            ),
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
      height: 206,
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
                  colors: [Colors.black.withOpacity(0.30), Colors.transparent],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: Row(
              children: [
                _roundBtn(Icons.arrow_back_rounded,
                    () => context.canPop() ? context.pop() : context.go(AppRoutes.home)),
                const Spacer(),
                // Share this shop's link (same flow as sharing a product).
                Builder(
                  builder: (buttonContext) => _roundBtn(
                    Icons.share_outlined,
                    () => _shareShop(buttonContext, shop),
                  ),
                ),
                const SizedBox(width: 10),
                _roundBtn(Icons.favorite_border_rounded,
                    () => context.push(AppRoutes.wishlist)),
              ],
            ),
          ),
          Positioned(
            left: 16,
            bottom: 0,
            child: ShopLogo(shop: shop, size: 72),
          ),
        ],
      ),
    );
  }

  /// Opens the phone's share sheet (WhatsApp, Telegram, SMS, ...) with the
  /// shop's name and its public link (`<server>/s/<id>`), which opens in any
  /// browser with a preview of the shop.
  Future<void> _shareShop(BuildContext buttonContext, Shop shop) async {
    final l10n = AppLocalizations.of(context)!;
    // iPad shows the share sheet as a popover next to the button.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    try {
      await Share.share(
        l10n.shopShareText(shop.name, ApiConstants.shopShareUrl(shop.id)),
        subject: shop.name,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (mounted) AppToast.error(context, l10n.somethingWentWrong);
    }
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            shape: BoxShape.circle,
            boxShadow: HomeDesign.softShadow,
          ),
          child: Icon(icon, size: 21, color: HomeDesign.ink),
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
                  style: HomeDesign.headerStrong
                      .copyWith(fontSize: 22, height: 1.2)),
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
                style: HomeDesign.caption.copyWith(fontSize: 13)),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            RatingChip(rating: shop.rating, reviews: shop.reviewsCount, size: 13),
            if (shop.location != null) ...[
              const SizedBox(width: 12),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.location_on_outlined,
                    size: 15, color: HomeDesign.brandGreen),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(shop.location!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeDesign.body.copyWith(fontSize: 13)),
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
                  backgroundColor: HomeDesign.brandGreen,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800),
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
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
          border: Border.all(color: HomeDesign.line),
          boxShadow: kShopsCardShadow,
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _tab = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _tab == i ? HomeDesign.brandGreen : Colors.transparent,
                      borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                      boxShadow: _tab == i
                          ? const [
                              BoxShadow(
                                  color: Color(0x330E7A32),
                                  blurRadius: 10,
                                  offset: Offset(0, 3)),
                            ]
                          : null,
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: HomeDesign.tileLabel.copyWith(
                        fontSize: 13.5,
                        fontWeight: _tab == i ? FontWeight.w800 : FontWeight.w700,
                        color: _tab == i ? Colors.white : HomeDesign.inkSoft,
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
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: HomeDesign.brandGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: HomeDesign.caption),
                    const SizedBox(height: 1),
                    Text(value,
                        style: HomeDesign.productName.copyWith(
                            fontSize: 14, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        );
    // Only business details: the seller's phone, email and street address are
    // never sent or shown (orders and help go through Taksh).
    final about = shop.about;
    final categories =
        (about?.categories.isNotEmpty ?? false) ? about!.categories : shop.categories;
    final since = about?.memberSince;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final distance = shop.distanceKm;
    final rows = <Widget>[
      row(Icons.storefront_rounded, 'Shop', shop.name),
      if (about?.businessName != null)
        row(Icons.business_rounded, 'Business name', about!.businessName!),
      if (about?.ownerName != null)
        row(Icons.person_outline_rounded, 'Owner', about!.ownerName!),
      if (about?.verified ?? false)
        row(Icons.verified_outlined, 'Status', 'Verified seller'),
      if (since != null)
        row(Icons.event_available_outlined, 'Selling on Taksh since',
            '${months[since.month - 1]} ${since.year}'),
      if (about?.area != null)
        row(Icons.location_on_outlined, 'Location', about!.area!)
      else if (shop.location != null)
        row(Icons.location_on_outlined, 'Location', shop.location!),
      if (distance != null)
        row(Icons.near_me_outlined, 'Distance',
            '${distance.toStringAsFixed(1)} km away${shop.quickAvailable ? ' • Quick delivery' : ''}'),
      if (categories.isNotEmpty)
        row(Icons.category_outlined, 'Sells', categories.join(', ')),
      row(Icons.inventory_2_outlined, 'Products', '${shop.productsCount}'),
      if (shop.reviewsCount > 0)
        row(Icons.star_outline_rounded, 'Rating',
            '${shop.rating.toStringAsFixed(1)} (${shop.reviewsCount} reviews)'),
      if (about?.gstNumber != null)
        row(Icons.receipt_long_outlined, 'GSTIN', about!.gstNumber!),
      if (about?.fssaiNumber != null)
        row(Icons.verified_user_outlined, 'FSSAI licence no.', about!.fssaiNumber!),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: HomeDesign.cardRadius,
          border: Border.all(color: HomeDesign.line),
          boxShadow: kShopsCardShadow,
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const Divider(height: 1, thickness: 1, color: HomeDesign.line),
              rows[i],
            ],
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
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: HomeDesign.cardRadius,
          border: Border.all(color: HomeDesign.line),
          boxShadow: kShopsCardShadow,
        ),
        child: Row(
          children: [
            for (final it in items)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(it.$1, color: HomeDesign.brandGreen, size: 20),
                    ),
                    const SizedBox(height: 6),
                    Text(it.$2,
                        textAlign: TextAlign.center,
                        style: HomeDesign.tileLabel.copyWith(
                            fontSize: 10.5, color: HomeDesign.inkSoft)),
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
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
            child: Text('No categories yet', style: HomeDesign.body)),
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
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: HomeDesign.cardRadius,
                  border: Border.all(color: HomeDesign.line),
                  boxShadow: kShopsCardShadow,
                ),
                child: Column(
                  children: [
                    Container(
                      height: 72,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: HomeDesign.tint(c.id),
                        borderRadius: HomeDesign.tileRadius,
                      ),
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: ShopImage(
                          url: c.imageUrl,
                          width: 60,
                          height: 60,
                          fallback: SizedBox(
                            width: 60,
                            height: 60,
                            child: Icon(ShopCategoryTile.iconFor(c.name),
                                size: 30, color: HomeDesign.brandGreen),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(c.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.tileLabel.copyWith(
                            fontSize: 12, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        borderRadius:
                            BorderRadius.circular(HomeDesign.radiusPill),
                      ),
                      child: Text('${c.count} items',
                          style: HomeDesign.caption.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: HomeDesign.brandGreenDark)),
                    ),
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
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.shopping_bag_outlined,
                      size: 17, color: HomeDesign.brandGreen),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Products',
                      style: HomeDesign.headerStrong.copyWith(fontSize: 17)),
                ),
                GestureDetector(
                  onTap: () => _openProducts(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: HomeDesign.brandGreenSoft,
                      borderRadius:
                          BorderRadius.circular(HomeDesign.radiusPill),
                    ),
                    child: Text('View All  →',
                        style: HomeDesign.viewAll.copyWith(fontSize: 12.5)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              // 3 products in every row; the cell height follows its width.
              const cols = HomeDesign.productsPerRow;
              final cellWidth = (c.maxWidth - 14 * 2 - 8 * (cols - 1)) / cols;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisExtent: CompactProductCard.heightFor(cellWidth),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 10,
                ),
                itemCount: _products.length,
                itemBuilder: (_, i) => CompactProductCard(
                  product: _products[i],
                  onTap: () => openCommonProduct(context, _products[i]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
