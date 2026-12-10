import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/core/image_search/image_search.dart';
import 'package:taksh_e_commerce/features/categories/presentation/widgets/category_product_card.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/product.dart';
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

  final List<Product> _products = [];
  List<ShopCategory> _categories = const [];
  String? _name;
  int? _categoryId;
  String _search = '';
  bool _searching = false;
  int _page = 1;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _name = widget.shopName;
    _categories = widget.categories;
    _categoryId = widget.initialCategoryId;
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        _load();
      }
    });
    if (_name == null || _categories.isEmpty) _loadShop();
    _load(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // Opened from a link with only the id: fetch the name and categories.
  Future<void> _loadShop() async {
    try {
      final shop = await _api.getShop(widget.shopId);
      if (!mounted) return;
      setState(() {
        _name = shop.name;
        _categories = shop.categoryList;
      });
    } catch (_) {}
  }

  Future<void> _load({bool reset = false}) async {
    if (!reset && (_loading || _loadingMore || !_hasMore)) return;
    final id = ++_requestId;
    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final next = reset ? 1 : _page + 1;
      final res = await _api.getShopProducts(
        widget.shopId,
        categoryId: _categoryId,
        search: _search,
        page: next,
      );
      if (!mounted || id != _requestId) return;
      setState(() {
        if (reset) _products.clear();
        _products.addAll(res.products);
        _page = res.currentPage;
        _hasMore = res.hasNextPage;
        _loading = false;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = 'Could not load products. Please try again.';
        _loading = false;
        _loadingMore = false;
      });
    }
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
    return Scaffold(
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
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
    }
    if (_error != null) {
      return Center(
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
            Text(_error!, textAlign: TextAlign.center, style: HomeDesign.body),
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
    }
    if (_products.isEmpty) {
      return Center(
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
    }
    return LayoutBuilder(builder: (context, c) {
      const cols = HomeDesign.productsPerRow;
      final cellWidth = (c.maxWidth - 14 * 2 - 12 * (cols - 1)) / cols;
      return GridView.builder(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisExtent:
              CategoryProductCard.gridExtent(cellWidth, showDeliveryTime: false),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _products.length + (_loadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i >= _products.length) {
            return Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: HomeDesign.brandGreen),
              ),
            );
          }
          return CategoryProductCard(
            product: _products[i],
            showDeliveryTime: false,
          );
        },
      );
    });
  }
}
