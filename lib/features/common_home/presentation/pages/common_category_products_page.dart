import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/common_listing_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/home_navigation.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/category_widgets.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_states.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/category.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Products of one category (common mode), 4 cards in every row. On top: the
/// same round category carousel as the home (tap one to switch category in
/// place), then the category's sub-categories as chips. Opened from a category card, the
/// home's category strip, a category banner or "View All" of similar products.
///
/// [categoryId] may be a parent or a sub-category: a sub-category opens its
/// parent with that chip selected. Null lists every product ("All products",
/// opened by a banner); a category tapped in the carousel then narrows it.
class CommonCategoryProductsPage extends StatefulWidget {
  final int? categoryId;
  final int? initialSubcategoryId;

  const CommonCategoryProductsPage({super.key, required this.categoryId, this.initialSubcategoryId});

  /// Every product, nearest seller first (no category).
  const CommonCategoryProductsPage.all({super.key})
      : categoryId = null,
        initialSubcategoryId = null;

  @override
  State<CommonCategoryProductsPage> createState() => _CommonCategoryProductsPageState();
}

class _CommonCategoryProductsPageState extends State<CommonCategoryProductsPage> {
  static const double _gap = 8;
  static const int _perRow = HomeDesign.productsPerRow;

  final GetCommonCategories _getCategories = getIt<GetCommonCategories>();
  final CommonListingCubit _listing = getIt<CommonListingCubit>();
  final ScrollController _scroll = ScrollController();

  /// The parent category shown (null until the list arrives, or when the id
  /// is not in it: the products of [widget.categoryId] are listed anyway).
  CommonCategory? _parent;

  /// Every top-level category, for the carousel on top (as the home shows it).
  List<Category> _strip = const [];
  List<CommonCategory> _all = const [];
  int? _subId;
  bool _resolved = false;
  bool _started = false;
  CatalogLocation _location = CatalogLocation.none;
  String? _locationKey;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) _listing.loadMore();
    });
    GuestLocation.instance.addListener(_onLocation);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onLocation());
  }

  @override
  void dispose() {
    GuestLocation.instance.removeListener(_onLocation);
    _scroll.dispose();
    _listing.close();
    super.dispose();
  }

  void _onLocation() {
    if (!mounted) return;
    final snapshot = readCatalogLocation(context);
    if (snapshot.pending || snapshot.location.key == _locationKey) return;
    _locationKey = snapshot.location.key;
    _location = snapshot.location;
    _resolveCategory();
  }

  /// Finds the category's name and chips, then lists its products. The
  /// products load even when the category list fails.
  Future<void> _resolveCategory() async {
    final request = ++_request;
    if (!_resolved) {
      final result = await _getCategories(_location);
      if (!mounted || request != _request) return;
      final list = result.fold((_) => const <CommonCategory>[], (l) => l);
      final wanted = widget.categoryId;
      CommonCategory? parent = wanted == null ? null : list.where((c) => c.id == wanted).firstOrNull;
      int? sub = widget.initialSubcategoryId;
      if (parent == null && wanted != null) {
        parent = list.where((c) => c.children.any((s) => s.id == wanted)).firstOrNull;
        if (parent != null) sub = wanted;
      }
      setState(() {
        _all = list;
        _strip = [
          for (final c in list)
            Category(
              id: c.id,
              name: c.name,
              slug: '',
              imageUrl: c.imageUrl,
              iconUrl: c.iconUrl,
              status: 'active',
            ),
        ];
        _parent = parent;
        _subId = parent?.children.any((s) => s.id == sub) == true ? sub : null;
        // Retried on the next location change when the list could not load.
        _resolved = result.isRight();
      });
    }
    _loadProducts();
  }

  void _loadProducts() {
    final id = _subId ?? _parent?.id ?? widget.categoryId;
    _started = true;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _listing.load(_location, categoryId: id);
  }

  /// A category tapped in the top carousel: list its products here.
  void _selectCategory(Category tapped) {
    final next = _all.where((c) => c.id == tapped.id).firstOrNull;
    if (next == null || next.id == _parent?.id) return;
    setState(() {
      _parent = next;
      _subId = null;
    });
    _loadProducts();
  }

  void _selectSub(int? id) {
    if (id == _subId) return;
    setState(() => _subId = id);
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = _parent?.name ?? (widget.categoryId == null ? l10n.homeAllProducts : l10n.categoriesTab);
    return BlocListener<AddressBloc, AddressState>(
      listener: (_, __) => _onLocation(),
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, HomeDesign.page),
        appBar: AppBar(
          backgroundColor: HomeDesign.page,
          surfaceTintColor: HomeDesign.page,
          elevation: 0,
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: HomeDesign.ink),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.categories);
              }
            },
          ),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: HomeDesign.sectionTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded, color: HomeDesign.ink),
              onPressed: () => context.push(AppRoutes.search),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_strip.length > 1 || (_parent != null && _parent!.children.isNotEmpty))
              Container(
                width: double.infinity,
                // A light wash of the theme colour behind the carousel.
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [HomeDesign.brandGreenSoft, Color.lerp(HomeDesign.brandGreenSoft, Colors.white, 0.7)!],
                  ),
                ),
                child: Column(
                  children: [
                    if (_strip.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 4),
                        child: CategoryStrip(
                          // A new key per category scrolls the new one into view.
                          key: ValueKey('strip-${_parent?.id}'),
                          categories: _strip,
                          selectedId: _parent?.id,
                          onTap: _selectCategory,
                        ),
                      ),
                    if (_parent != null && _parent!.children.isNotEmpty)
                      _SubChips(parent: _parent!, selectedId: _subId, onSelect: _selectSub),
                  ],
                ),
              ),
            const Divider(height: 1, color: HomeDesign.line),
            Expanded(child: _products(l10n)),
          ],
        ),
      ),
    );
  }

  Widget _products(AppLocalizations l10n) {
    return BlocBuilder<CommonListingCubit, CommonListingState>(
      bloc: _listing,
      builder: (context, state) {
        // Spinner until the first page was asked for (the location may still be loading).
        if (state.loading || !_started) {
          return Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
        }
        if (state.error != null) {
          return SingleChildScrollView(
            child: HomeErrorView(offline: state.offline, message: state.error!, onRetry: _loadProducts),
          );
        }
        if (state.products.isEmpty) {
          return SingleChildScrollView(
            child: HomeMessageView(
              icon: Icons.inventory_2_outlined,
              title: l10n.noProductsFound,
              body: l10n.homeProductNotHere,
            ),
          );
        }
        return RefreshIndicator(
          color: HomeDesign.brandGreen,
          onRefresh: () async => _loadProducts(),
          child: LayoutBuilder(
            builder: (context, c) {
              const pad = HomeDesign.pagePadding - 4;
              final cardWidth = (c.maxWidth - pad * 2 - _gap * (_perRow - 1)) / _perRow;
              return CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(pad, 12, pad, 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _perRow,
                        crossAxisSpacing: _gap,
                        mainAxisSpacing: _gap + 2,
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
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: HomeDesign.brandGreen),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _SubChips extends StatelessWidget {
  final CommonCategory parent;
  final int? selectedId;
  final ValueChanged<int?> onSelect;

  const _SubChips({required this.parent, required this.selectedId, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget chip(String label, int? id) {
      final selected = id == selectedId;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onSelect(id),
          showCheckmark: false,
          selectedColor: HomeDesign.brandGreen,
          backgroundColor: Colors.white,
          shape: const StadiumBorder(),
          side: BorderSide(color: selected ? HomeDesign.brandGreen : HomeDesign.line),
          labelStyle: HomeDesign.caption.copyWith(
            color: selected ? Colors.white : HomeDesign.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 8, HomeDesign.pagePadding, 6),
        children: [
          chip(l10n.homeAllInCategory, null),
          for (final s in parent.children) chip(s.name, s.id),
        ],
      ),
    );
  }
}
