import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/common_listing_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/home_navigation.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/core/image_search/image_search.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';
import 'package:taksh_e_commerce/features/shops/presentation/widgets/shop_widgets.dart';

/// What the details page hands to the products route (all optional).
class ShopProductsArgs {
  final String? shopName;
  final List<ShopCategory> categories;
  final int? categoryId;

  const ShopProductsArgs({
    this.shopName,
    this.categories = const [],
    this.categoryId,
  });
}

/// "<Shop> Products": category chips, search and the shop's product grid.
class ShopProductsPage extends StatefulWidget {
  final int shopId;
  final String? shopName;
  final List<ShopCategory> categories;
  final int? initialCategoryId;

  const ShopProductsPage({
    super.key,
    required this.shopId,
    this.shopName,
    this.categories = const [],
    this.initialCategoryId,
  });

  @override
  State<ShopProductsPage> createState() => _ShopProductsPageState();
}

class _ShopProductsPageState extends State<ShopProductsPage> {
  final _api = ShopsApi();
  final _scroll = ScrollController();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  /// The shop's products, page by page (Standard and 30 minute ones, each in
  /// the version the customer can get here; the next page loads on scroll).
  final CommonListingCubit _listing = getIt<CommonListingCubit>();
  CatalogLocation _location = CatalogLocation.none;
  bool _started = false;
  List<ShopCategory> _categories = const [];
  String? _name;
  int? _categoryId;
  String _search = '';
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _name = widget.shopName;
    _categories = widget.categories;
    _categoryId = widget.initialCategoryId;
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        _listing.loadMore();
      }
    });
    if (_name == null || _categories.isEmpty) _loadShop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _location = readCatalogLocation(context).location;
      } catch (_) {
        _location = CatalogLocation.none; // location blocs not reachable here
      }
      _load(reset: true);
    });
  }

  /// Another address / place was chosen: list what this shop offers there.
  void _onLocation(CatalogLocation location) {
    if (location.key == _location.key) return;
    _location = location;
    _load(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchCtrl.dispose();
    _listing.close();
    super.dispose();
  }

  // Opened from a link with only the id: fetch the name and categories.
  Future<void> _loadShop() async {
    try {
      final shop = await _api.getShop(widget.shopId, location: _location);
      if (!mounted) return;
      setState(() {
        _name = shop.name;
        _categories = shop.categoryList;
      });
    } catch (_) {}
  }

  void _load({bool reset = false}) {
    _started = true;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _listing.load(_location, categoryId: _categoryId, vendorId: widget.shopId, search: _search);
  }

  /// What the customer said: open the search box with it and search.
  void _onVoice(String text) {
    _debounce?.cancel();
    _searchCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _searching = true);
    _search = text.trim();
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return CatalogLocationListener(
      onChanged: _onLocation,
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, kShopsPageBg),
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              if (_categories.isNotEmpty) _chips(),
              Expanded(child: _content()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: HomeDesign.line)),
        ),
        child: Row(
          children: [
            const ShopBackButton(),
            Expanded(
              child: _searching
                  ? TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      style: HomeDesign.productName.copyWith(fontSize: 14),
                      cursorColor: HomeDesign.brandGreen,
                      decoration: InputDecoration(
                        hintText: 'Search in this shop',
                        hintStyle: HomeDesign.searchHint,
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(HomeDesign.radiusPill),
                          borderSide:
                              BorderSide(color: HomeDesign.searchBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(HomeDesign.radiusPill),
                          borderSide:
                              BorderSide(color: HomeDesign.searchBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(HomeDesign.radiusPill),
                          borderSide: BorderSide(
                              color: HomeDesign.brandGreen, width: 1.6),
                        ),
                      ),
                      onChanged: (v) {
                        _debounce?.cancel();
                        _debounce = Timer(const Duration(milliseconds: 450), () {
                          _search = v.trim();
                          _load(reset: true);
                        });
                      },
                    )
                  : Text(
                      '${_name ?? 'Shop'} Products',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: HomeDesign.headerStrong.copyWith(fontSize: 17),
                    ),
            ),
            VoiceSearchButton(onResult: _onVoice, color: Colors.black87),
            const ImageSearchButton(color: Colors.black87),
            IconButton(
              onPressed: () {
                setState(() => _searching = !_searching);
                if (!_searching && _search.isNotEmpty) {
                  _searchCtrl.clear();
                  _search = '';
                  _load(reset: true);
                }
              },
              icon: Icon(
                  _searching ? Icons.close_rounded : Icons.search_rounded,
                  size: 25,
                  color: HomeDesign.ink),
            ),
          ],
        ),
      );

  Widget _chips() => Container(
        height: 56,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: HomeDesign.line)),
        ),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          children: [
            ShopChip(
              label: 'All',
              selected: _categoryId == null,
              onTap: () {
                if (_categoryId == null) return;
                _categoryId = null;
                _load(reset: true);
              },
            ),
            for (final c in _categories) ...[
              const SizedBox(width: 8),
              ShopChip(
                label: c.name,
                selected: _categoryId == c.id,
                onTap: () {
                  if (_categoryId == c.id) return;
                  _categoryId = c.id;
                  _load(reset: true);
                },
              ),
            ],
          ],
        ),
      );

  Widget _content() {
    return BlocBuilder<CommonListingCubit, CommonListingState>(
      bloc: _listing,
      builder: (context, state) {
        if (state.loading || !_started) {
          return Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
        }
        if (state.error != null) return _errorView(state.error!);
        if (state.products.isEmpty) return _emptyView();
        return RefreshIndicator(
          color: HomeDesign.brandGreen,
          onRefresh: () async => _load(reset: true),
          child: _grid(state),
        );
      },
    );
  }

  Widget _errorView(String message) => Center(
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
              child: Icon(Icons.wifi_off_rounded,
                  size: 32, color: HomeDesign.brandGreen),
            ),
            const SizedBox(height: 14),
            Text('Could not load products. Please try again.',
                textAlign: TextAlign.center, style: HomeDesign.body),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: HomeDesign.brandGreen,
                elevation: 0,
                minimumSize: const Size(140, 48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                textStyle:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              onPressed: () => _load(reset: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );

  Widget _emptyView() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.inventory_2_outlined,
                  size: 36, color: HomeDesign.brandGreen),
            ),
            const SizedBox(height: 14),
            Text('No products found', style: HomeDesign.headerStrong),
          ],
        ),
      );

  Widget _grid(CommonListingState state) {
    return LayoutBuilder(builder: (context, c) {
      const perRow = HomeDesign.productsPerRow;
      const gap = 8.0;
      const pad = HomeDesign.pagePadding - 4;
      final cardWidth = (c.maxWidth - pad * 2 - gap * (perRow - 1)) / perRow;
      return CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(pad, 12, pad, 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: perRow,
                crossAxisSpacing: gap,
                mainAxisSpacing: gap + 2,
                mainAxisExtent: CompactProductCard.heightFor(cardWidth),
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => CompactProductCard(
                  product: state.products[i],
                  onTap: () => openCommonProduct(context, state.products[i]),
                ),
                childCount: state.products.length,
              ),
            ),
          ),
          if (state.loadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: HomeDesign.brandGreen),
                ),
              ),
            ),
        ],
      );
    });
  }
}
