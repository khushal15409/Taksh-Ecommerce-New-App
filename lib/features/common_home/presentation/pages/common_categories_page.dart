import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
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
import 'package:taksh_e_commerce/features/common_home/presentation/pages/services_page.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_states.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/product_layouts.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Categories of the common mode: one list for Quick and Standard (no tabs).
/// Shop and Services menus on top, then a left rail of parent categories,
/// sub-category chips, and the products of the choice, each in the version
/// available at the customer's location.
class CommonCategoriesPage extends StatefulWidget {
  final int? initialCategoryId;
  final int? initialSubcategoryId;

  const CommonCategoriesPage({super.key, this.initialCategoryId, this.initialSubcategoryId});

  @override
  State<CommonCategoriesPage> createState() => _CommonCategoriesPageState();
}

class _CommonCategoriesPageState extends State<CommonCategoriesPage> {
  final GetCommonCategories _getCategories = getIt<GetCommonCategories>();
  final CommonListingCubit _listing = getIt<CommonListingCubit>();
  final ScrollController _scroll = ScrollController();

  List<CommonCategory> _categories = const [];
  bool _loading = true;
  String? _error;
  bool _offline = false;
  CommonCategory? _parent;
  int? _subId;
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
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _getCategories(_location);
    if (!mounted || request != _request) return;
    result.fold(
      (f) => setState(() {
        _loading = false;
        _error = f.message;
        _offline = f is NetworkFailure;
      }),
      (list) {
        final parents = list.where((c) => c.productsCount > 0 || c.children.isNotEmpty).toList();
        CommonCategory? parent = _parent == null ? null : parents.where((c) => c.id == _parent!.id).firstOrNull;
        int? sub = _subId;
        if (parent == null && widget.initialCategoryId != null) {
          final wanted = widget.initialCategoryId!;
          parent = parents.where((c) => c.id == wanted).firstOrNull;
          if (parent == null) {
            // A sub-category id given as the category: open its parent on it.
            parent = parents.where((c) => c.children.any((s) => s.id == wanted)).firstOrNull;
            if (parent != null) sub = wanted;
          }
          sub ??= widget.initialSubcategoryId;
        }
        parent ??= parents.firstOrNull;
        setState(() {
          _categories = parents;
          _loading = false;
          _parent = parent;
          _subId = parent?.children.any((s) => s.id == sub) == true ? sub : null;
        });
        _loadProducts();
      },
    );
  }

  void _loadProducts() {
    final id = _subId ?? _parent?.id;
    if (id == null) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _listing.load(_location, categoryId: id);
  }

  void _selectParent(CommonCategory c) {
    if (c.id == _parent?.id && _subId == null) return;
    setState(() {
      _parent = c;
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
    return BlocListener<AddressBloc, AddressState>(
      listener: (_, __) => _onLocation(),
      child: Scaffold(
        backgroundColor: HomeDesign.page,
        appBar: AppBar(
          backgroundColor: HomeDesign.page,
          surfaceTintColor: HomeDesign.page,
          automaticallyImplyLeading: false,
          title: Text(l10n.categoriesTab, style: HomeDesign.sectionTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded, color: HomeDesign.ink),
              onPressed: () => context.push(AppRoutes.search),
            ),
          ],
        ),
        body: Column(
          children: [
            _MenuRow(
              onShop: () => context.push(AppRoutes.shops),
              onServices: () => context.push(ServicesPage.route),
            ),
            const Divider(height: 1, color: HomeDesign.line),
            Expanded(child: _body(l10n)),
          ],
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (_loading && _categories.isEmpty) return const Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
    if (_error != null && _categories.isEmpty) {
      return SingleChildScrollView(
        child: HomeErrorView(offline: _offline, message: _error!, onRetry: _loadCategories),
      );
    }
    if (_categories.isEmpty) {
      return SingleChildScrollView(
        child: HomeMessageView(icon: Icons.category_outlined, title: l10n.homeEmptyTitle, body: l10n.homeEmptyBody),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ParentRail(categories: _categories, selectedId: _parent?.id, onTap: _selectParent),
        const VerticalDivider(width: 1, color: HomeDesign.line),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_parent != null && _parent!.children.isNotEmpty)
                _SubChips(parent: _parent!, selectedId: _subId, onSelect: _selectSub),
              Expanded(child: _products(l10n)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _products(AppLocalizations l10n) {
    return BlocBuilder<CommonListingCubit, CommonListingState>(
      bloc: _listing,
      builder: (context, state) {
        if (state.loading) return const Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen));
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
            builder: (context, c) => CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(10),
                  sliver: SliverGrid(
                    gridDelegate: commonProductGridDelegate(c.maxWidth - 20),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => CommonProductCard(
                        product: state.products[i],
                        onTap: () => openCommonProduct(context, state.products[i]),
                      ),
                      childCount: state.products.length,
                    ),
                  ),
                ),
                if (state.loadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2.4, color: HomeDesign.brandGreen)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "Shop" and "Services" menus at the top of Categories (same colours as the
/// home's hero tiles): they open the Shops list and the Services screen.
class _MenuRow extends StatelessWidget {
  final VoidCallback onShop;
  final VoidCallback onServices;

  const _MenuRow({required this.onShop, required this.onServices});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 4, HomeDesign.pagePadding, 10),
      child: Row(
        children: [
          Expanded(
            child: _MenuTile(
              label: l10n.homeShopTitle,
              icon: Icons.storefront_rounded,
              colors: HomeDesign.shopTile,
              accent: HomeDesign.orange,
              onTap: onShop,
            ),
          ),
          const SizedBox(width: HomeDesign.itemGap),
          Expanded(
            child: _MenuTile(
              label: l10n.homeServicesTitle,
              icon: Icons.home_repair_service_rounded,
              colors: HomeDesign.servicesTile,
              accent: HomeDesign.brandGreenDark,
              onTap: onServices,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> colors;
  final Color accent;
  final VoidCallback onTap;

  const _MenuTile({
    required this.label,
    required this.icon,
    required this.colors,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: HomeDesign.tileRadius,
          child: Ink(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: HomeDesign.tileRadius,
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
              boxShadow: HomeDesign.softShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(icon, size: 20, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HomeDesign.productName.copyWith(fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ParentRail extends StatelessWidget {
  final List<CommonCategory> categories;
  final int? selectedId;
  final ValueChanged<CommonCategory> onTap;

  const _ParentRail({required this.categories, required this.selectedId, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final c = categories[i];
          final selected = c.id == selectedId;
          return InkWell(
            onTap: () => onTap(c),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              decoration: BoxDecoration(
                color: selected ? HomeDesign.brandGreenSoft : null,
                border: Border(
                  left: BorderSide(color: selected ? HomeDesign.brandGreen : Colors.transparent, width: 3),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(color: HomeDesign.tint(i), borderRadius: BorderRadius.circular(14)),
                    clipBehavior: Clip.antiAlias,
                    child: c.picture == null
                        ? const Icon(Icons.category_outlined, color: HomeDesign.brandGreen)
                        : Image.network(
                            c.picture!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.category_outlined, color: HomeDesign.brandGreen),
                          ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    c.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: HomeDesign.tileLabel.copyWith(
                      fontSize: 11,
                      color: selected ? HomeDesign.brandGreenDark : HomeDesign.inkSoft,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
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
          side: BorderSide(color: selected ? HomeDesign.brandGreen : HomeDesign.line),
          labelStyle: HomeDesign.caption.copyWith(
            color: selected ? Colors.white : HomeDesign.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        children: [
          chip(l10n.homeAllInCategory, null),
          for (final s in parent.children) chip(s.name, s.id),
        ],
      ),
    );
  }
}
