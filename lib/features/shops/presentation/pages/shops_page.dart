import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';
import 'package:taksh_e_commerce/features/shops/presentation/widgets/shop_widgets.dart';

/// "Shops" listing: banner, search, category chips, sort and the shop cards.
class ShopsPage extends StatefulWidget {
  const ShopsPage({super.key});

  @override
  State<ShopsPage> createState() => _ShopsPageState();
}

class _ShopsPageState extends State<ShopsPage> {
  static const _sorts = {
    'nearest': 'Nearest',
    'popular': 'Popular',
    'name': 'Name (A-Z)',
    'newest': 'Newest',
  };

  final _api = ShopsApi();
  final _scroll = ScrollController();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  final List<Shop> _shops = [];
  List<ShopCategory> _categories = const [];
  int? _categoryId;
  String _sort = 'popular';
  String _search = '';
  int _page = 1;
  int _total = 0;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _requestId = 0;

  /// The customer's location: shops get their distance, and "Nearest" (the
  /// default when it is known) orders by it. Never invented.
  CatalogLocation _location = CatalogLocation.none;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _location = readCatalogLocation(context).location;
      } catch (_) {
        _location = CatalogLocation.none; // location blocs not reachable here
      }
      if (_location.hasCoordinates) _sort = 'nearest';
      _load(reset: true);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
      _load();
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (!reset && (_loading || _loadingMore || !_hasMore)) return;
    final id = ++_requestId;
    setState(() {
      if (reset) {
        _loading = true;
        _page = 1;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final next = reset ? 1 : _page + 1;
      final res = await _api.getShops(
        search: _search,
        categoryId: _categoryId,
        sort: _sort,
        page: next,
        latitude: _location.latitude,
        longitude: _location.longitude,
        pincode: _location.pincode,
      );
      if (!mounted || id != _requestId) return;
      setState(() {
        if (reset) _shops.clear();
        _shops.addAll(res.shops);
        if (res.categories.isNotEmpty) _categories = res.categories;
        _page = res.currentPage;
        _total = res.total;
        _hasMore = res.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = 'Could not load shops. Please try again.';
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _search = value.trim();
      _load(reset: true);
    });
  }

  /// What the customer said: put it in the box and search right away.
  void _onVoice(String text) {
    _debounce?.cancel();
    _searchCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _search = text.trim();
    _load(reset: true);
  }

  void _pickCategory(int? id) {
    if (_categoryId == id) return;
    _categoryId = id;
    _load(reset: true);
  }

  Future<void> _openSortSheet() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text('Sort by',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            for (final e in _sorts.entries.where((e) => e.key != 'nearest' || _location.hasCoordinates))
              ListTile(
                title: Text(e.value),
                trailing: _sort == e.key
                    ? const Icon(Icons.check_circle_rounded, color: kShopAccent)
                    : null,
                onTap: () => Navigator.pop(ctx, e.key),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null && picked != _sort) {
      _sort = picked;
      _load(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/shops/shops_page_bg.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          SafeArea(child: _scrollView()),
        ],
      ),
    );
  }

  Widget _scrollView() {
    return RefreshIndicator(
          color: kShopAccent,
          onRefresh: () => _load(reset: true),
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: const ShopBanners(),
                ),
              ),
              SliverToBoxAdapter(child: _searchRow()),
              SliverToBoxAdapter(child: _chipRow()),
              SliverToBoxAdapter(child: _countRow()),
              ..._body(),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
        child: Row(
          children: [
            const ShopBackButton(),
            const Expanded(
              child: Center(
                child: Text('Shops',
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              ),
            ),
            IconButton(
              onPressed: () => context.push(AppRoutes.wishlist),
              icon: const Icon(Icons.favorite_border_rounded, size: 26),
            ),
          ],
        ),
      );

  Widget _searchRow() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search shops, brands or categories...',
                    hintStyle: const TextStyle(fontSize: 13.5, color: Colors.black45),
                    prefixIcon: const Icon(Icons.search_rounded, color: kShopAccent),
                    suffixIcon: VoiceSearchButton(onResult: _onVoice),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _openSortSheet,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                ),
                child: const Icon(Icons.tune_rounded, color: kShopAccentDark),
              ),
            ),
          ],
        ),
      );

  Widget _chipRow() => SizedBox(
        height: 94,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          children: [
            ShopCategoryTile(
              label: 'All Shops',
              icon: Icons.storefront_rounded,
              selected: _categoryId == null,
              onTap: () => _pickCategory(null),
            ),
            for (final c in _categories) ...[
              const SizedBox(width: 8),
              ShopCategoryTile(
                label: c.name,
                icon: ShopCategoryTile.iconFor(c.name),
                imageUrl: c.imageUrl,
                selected: _categoryId == c.id,
                onTap: () => _pickCategory(c.id),
              ),
            ],
          ],
        ),
      );

  Widget _countRow() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 12, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _loading ? 'Shops' : '$_total Shops Near You',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
            GestureDetector(
              onTap: _openSortSheet,
              child: Row(
                children: [
                  Text('Sort: ${_sorts[_sort]}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                ],
              ),
            ),
          ],
        ),
      );

  List<Widget> _body() {
    if (_loading) {
      return [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: Container(
                height: 148,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            childCount: 4,
          ),
        ),
      ];
    }
    if (_error != null) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kShopAccent),
                  onPressed: () => _load(reset: true),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ];
    }
    if (_shops.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(Icons.storefront_outlined, size: 56, color: Colors.black26),
                SizedBox(height: 10),
                Text('No shops found',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ];
    }
    return [
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: ShopListCard(shop: _shops[i]),
          ),
          childCount: _shops.length,
        ),
      ),
      if (_loadingMore)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          ),
        ),
    ];
  }
}
