import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/core/image_search/image_search.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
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

  /// The customer picked a sort themselves: a new location keeps it.
  bool _sortChosen = false;
  String _search = '';
  int _page = 1;
  int _total = 0;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _requestId = 0;
  bool _loadedOnce = false;

  bool get _hasLocation => _location.hasCoordinates || (_location.pincode?.isNotEmpty ?? false);

  /// The customer's location: shops get their distance, and "Nearest" (the
  /// default when it is known) orders by it. Never invented.
  CatalogLocation _location = CatalogLocation.none;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      var pending = false;
      try {
        final snapshot = readCatalogLocation(context);
        _location = snapshot.location;
        pending = snapshot.pending;
      } catch (_) {
        _location = CatalogLocation.none; // location blocs not reachable here
      }
      if (_location.hasCoordinates) _sort = 'nearest';
      // The addresses are still loading: the location listener loads the list
      // once the place is known (never a list for "no location").
      if (!pending) _load(reset: true);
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
    _loadedOnce = true;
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
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: HomeDesign.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Text('Sort by', style: HomeDesign.headerStrong),
            const SizedBox(height: 4),
            for (final e in _sorts.entries.where((e) => e.key != 'nearest' || _location.hasCoordinates))
              ListTile(
                title: Text(
                  e.value,
                  style: HomeDesign.productName.copyWith(
                    fontSize: 14.5,
                    fontWeight: _sort == e.key ? FontWeight.w800 : FontWeight.w600,
                    color: _sort == e.key ? HomeDesign.brandGreen : HomeDesign.ink,
                  ),
                ),
                trailing: _sort == e.key
                    ? Icon(Icons.check_circle_rounded, color: HomeDesign.brandGreen)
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
      _sortChosen = true;
      _load(reset: true);
    }
  }

  /// Another address / place was chosen: list the shops that deliver there.
  void _onLocation(CatalogLocation location) {
    if (_loadedOnce && location.key == _location.key) return;
    _location = location;
    if (!_location.hasCoordinates && _sort == 'nearest') {
      _sort = 'popular'; // "Nearest" needs coordinates
    } else if (_location.hasCoordinates && !_sortChosen) {
      _sort = 'nearest';
    }
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return CatalogLocationListener(
      onChanged: _onLocation,
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, kShopsPageBg),
        appBar: _appBar(),
        body: SafeArea(top: false, child: _scrollView()),
      ),
    );
  }

  Widget _scrollView() {
    return RefreshIndicator(
          color: HomeDesign.brandGreen,
          onRefresh: () => _load(reset: true),
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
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

  PreferredSizeWidget _appBar() => AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        // Opened as a bottom-menu tab there is nothing to go back to: no arrow.
        leading: context.canPop() ? const Center(child: ShopBackButton()) : null,
        centerTitle: true,
        title: Text('Shops',
            style: HomeDesign.headerStrong.copyWith(fontSize: 17)),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.wishlist),
            icon: const Icon(Icons.favorite_border_rounded,
                size: 24, color: HomeDesign.ink),
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
        ),
      );

  Widget _searchRow() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  border: Border.all(color: HomeDesign.searchBorder, width: 1.4),
                  boxShadow: HomeDesign.softShadow,
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  style: HomeDesign.productName.copyWith(fontSize: 14),
                  cursorColor: HomeDesign.brandGreen,
                  decoration: InputDecoration(
                    hintText: 'Search shops, brands or categories...',
                    hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13.5),
                    prefixIcon: Icon(Icons.search_rounded, color: HomeDesign.brandGreen),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VoiceSearchButton(onResult: _onVoice),
                        const ImageSearchButton(),
                        const SizedBox(width: 4),
                      ],
                    ),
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
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: HomeDesign.searchBorder, width: 1.4),
                  boxShadow: HomeDesign.softShadow,
                ),
                child: Icon(Icons.tune_rounded, color: HomeDesign.brandGreen),
              ),
            ),
          ],
        ),
      );

  Widget _chipRow() => SizedBox(
        height: 64,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                style: HomeDesign.headerStrong,
              ),
            ),
            GestureDetector(
              onTap: _openSortSheet,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                ),
                child: Row(
                  children: [
                    Text('Sort: ${_sorts[_sort]}',
                        style: HomeDesign.viewAll.copyWith(fontSize: 12.5)),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: HomeDesign.brandGreen),
                  ],
                ),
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
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Container(
                height: 158,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: HomeDesign.cardRadius,
                  border: Border.all(color: HomeDesign.line),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreenSoft,
                        borderRadius: HomeDesign.tileRadius,
                      ),
                    ),
                  ],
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
                Text(_error!,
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
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.storefront_outlined,
                      size: 38, color: HomeDesign.brandGreen),
                ),
                const SizedBox(height: 14),
                Text(
                  _hasLocation ? 'No shops within 10 km of you' : 'Select your delivery location',
                  textAlign: TextAlign.center,
                  style: HomeDesign.headerStrong,
                ),
                const SizedBox(height: 6),
                Text(
                  _hasLocation
                      ? 'We list the shops that are within 10 km of your location.'
                      : 'Choose an address to see the shops within 10 km of you.',
                  textAlign: TextAlign.center,
                  style: HomeDesign.body,
                ),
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
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: ShopListCard(shop: _shops[i]),
          ),
          childCount: _shops.length,
        ),
      ),
      if (_loadingMore)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: HomeDesign.brandGreen),
              ),
            ),
          ),
        ),
    ];
  }
}
