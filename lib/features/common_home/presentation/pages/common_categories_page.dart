import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/core/location/guest_location.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/pages/services_page.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/hero_tiles.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_section_header.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/home_states.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Categories tab of the common mode: the dashboard's Services and Shop tiles,
/// then every category as a card (no products here). A card opens that
/// category's product listing ([AppRoutes.categoriesToCategory]).
class CommonCategoriesPage extends StatefulWidget {
  const CommonCategoriesPage({super.key});

  @override
  State<CommonCategoriesPage> createState() => _CommonCategoriesPageState();
}

class _CommonCategoriesPageState extends State<CommonCategoriesPage> {
  static const int _perRow = 3;
  static const double _gap = 10;

  final GetCommonCategories _getCategories = getIt<GetCommonCategories>();
  final TextEditingController _searchCtrl = TextEditingController();

  /// What the customer typed (or said) in the category search, lower case.
  String _query = '';

  List<CommonCategory> _categories = const [];
  bool _loading = true;
  String? _error;
  bool _offline = false;
  CatalogLocation _location = CatalogLocation.none;
  String? _locationKey;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    GuestLocation.instance.addListener(_onLocation);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onLocation());
  }

  @override
  void dispose() {
    GuestLocation.instance.removeListener(_onLocation);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQuery(String value) => setState(() => _query = value.trim().toLowerCase());

  void _onVoice(String text) {
    _searchCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _onQuery(text);
  }

  /// The sub-category matching the search when its parent's name does not
  /// (the card then opens on that sub-category).
  CommonCategory? _matchingChild(CommonCategory c) {
    if (_query.isEmpty || c.name.toLowerCase().contains(_query)) return null;
    return c.children.where((s) => s.name.toLowerCase().contains(_query)).firstOrNull;
  }

  List<CommonCategory> get _visible => _query.isEmpty
      ? _categories
      : _categories
          .where((c) =>
              c.name.toLowerCase().contains(_query) ||
              c.children.any((s) => s.name.toLowerCase().contains(_query)))
          .toList();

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
      (list) => setState(() {
        _categories = list.where((c) => c.productsCount > 0 || c.children.isNotEmpty).toList();
        _loading = false;
      }),
    );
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
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(l10n.categoriesTab, style: HomeDesign.sectionTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded, color: HomeDesign.ink),
              onPressed: () => context.push(AppRoutes.search),
            ),
          ],
        ),
        body: RefreshIndicator(
          color: HomeDesign.brandGreen,
          onRefresh: _loadCategories,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 4)),
              // Same Services / Shop tiles as the dashboard.
              SliverToBoxAdapter(
                child: HeroTiles(
                  onServices: () => context.push(ServicesPage.route),
                  onShop: () => context.push(AppRoutes.shops),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: HomeDesign.sectionGap)),
              SliverToBoxAdapter(child: HomeSectionHeader(title: l10n.homeShopByCategory)),
              SliverToBoxAdapter(child: _searchBox(l10n)),
              ..._body(l10n),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchBox(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 0, HomeDesign.pagePadding, 14),
      child: SizedBox(
        height: 48,
        child: TextField(
          controller: _searchCtrl,
          onChanged: _onQuery,
          textInputAction: TextInputAction.search,
          style: HomeDesign.body.copyWith(color: HomeDesign.ink, fontSize: 15),
          decoration: InputDecoration(
            hintText: l10n.searchCategories,
            hintStyle: HomeDesign.searchHint,
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.search_rounded, color: HomeDesign.brandGreenDark),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: HomeDesign.inkMuted),
                    onPressed: () {
                      _searchCtrl.clear();
                      _onQuery('');
                    },
                  ),
                VoiceSearchButton(onResult: _onVoice),
                const SizedBox(width: 4),
              ],
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              borderSide: const BorderSide(color: HomeDesign.searchBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              borderSide: const BorderSide(color: HomeDesign.searchBorder, width: 1.3),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
              borderSide: const BorderSide(color: HomeDesign.brandGreen, width: 1.6),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(AppLocalizations l10n) {
    if (_loading && _categories.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator(color: HomeDesign.brandGreen)),
          ),
        ),
      ];
    }
    if (_error != null && _categories.isEmpty) {
      return [
        SliverToBoxAdapter(child: HomeErrorView(offline: _offline, message: _error!, onRetry: _loadCategories)),
      ];
    }
    if (_categories.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: HomeMessageView(icon: Icons.category_outlined, title: l10n.homeEmptyTitle, body: l10n.homeEmptyBody),
        ),
      ];
    }
    final visible = _visible;
    if (visible.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: HomeMessageView(icon: Icons.search_off_rounded, title: l10n.noResultsFound, body: ''),
        ),
      ];
    }
    return [
      SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.crossAxisExtent - HomeDesign.pagePadding * 2 - _gap * (_perRow - 1)) / _perRow;
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _perRow,
                crossAxisSpacing: _gap,
                mainAxisSpacing: _gap + 2,
                mainAxisExtent: CategoryCard.heightFor(width),
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final c = visible[i];
                  final child = _matchingChild(c);
                  return CategoryCard(
                    category: c,
                    index: i,
                    onTap: () => context.push(
                      AppRoutes.categoriesToCategory(c.id, subcategoryId: child?.id),
                    ),
                  );
                },
                childCount: visible.length,
              ),
            ),
          );
        },
      ),
    ];
  }
}

/// A category in the product-card style: white card, tinted picture box,
/// name and how many products it has here.
class CategoryCard extends StatelessWidget {
  final CommonCategory category;
  final int index;
  final VoidCallback onTap;

  const CategoryCard({super.key, required this.category, required this.index, required this.onTap});

  /// Height of a card [width] wide: picture (padding 6 + box) + name + count.
  static double heightFor(double width) => (width - 12) * 0.86 + 74;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const radius = HomeDesign.cardRadius;
    final picture = category.picture;
    final count = category.productsCount;
    Widget fallback() => const Center(child: Icon(Icons.category_outlined, size: 30, color: HomeDesign.brandGreen));

    return Semantics(
      button: true,
      label: category.name,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: HomeDesign.line),
              boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 14, offset: Offset(0, 5))],
            ),
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1 / 0.86,
                  child: Container(
                    decoration: BoxDecoration(
                      color: HomeDesign.tint(index),
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Soft round backdrop behind the picture.
                        Center(
                          child: FractionallySizedBox(
                            heightFactor: 0.86,
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: picture == null
                              ? fallback()
                              : CachedNetworkImage(
                                  imageUrl: picture,
                                  fit: BoxFit.contain,
                                  placeholder: (_, __) => const SizedBox.shrink(),
                                  errorWidget: (_, __, ___) => fallback(),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        category.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.tileLabel.copyWith(fontSize: 12, fontWeight: FontWeight.w800, color: HomeDesign.ink),
                      ),
                      if (count > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            l10n.itemsCount(count),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.caption.copyWith(fontSize: 10.5, color: HomeDesign.brandGreen),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
