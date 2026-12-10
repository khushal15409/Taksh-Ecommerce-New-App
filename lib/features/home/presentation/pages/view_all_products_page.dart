import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/voice/voice_search.dart';
import 'package:taksh_e_commerce/core/image_search/image_search.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/product_layouts.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

class ViewAllProductsArgs {
  final String title;
  final List<ProductModel> products;

  /// The dashboard these products came from is the Quick one. Used only for
  /// products whose own payload does not say (each product's flag wins).
  final bool isQuickDelivery;

  const ViewAllProductsArgs({
    required this.title,
    required this.products,
    this.isQuickDelivery = false,
  });
}

/// "View All" of a product section: the section's products, 4 in every row
/// (dashboard card style), with a search box over them.
class ViewAllProductsPage extends StatefulWidget {
  final ViewAllProductsArgs args;

  const ViewAllProductsPage({
    super.key,
    required this.args,
  });

  @override
  State<ViewAllProductsPage> createState() => _ViewAllProductsPageState();
}

class _ViewAllProductsPageState extends State<ViewAllProductsPage> {
  late final TextEditingController _searchController;
  late List<ProductModel> _filteredProducts;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredProducts = widget.args.products;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredProducts = widget.args.products;
      } else {
        _filteredProducts = widget.args.products
            .where(
              (product) =>
                  product.name.toLowerCase().contains(query) ||
                  (product.brand ?? '').toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, HomeDesign.page),
      appBar: AppBar(
        backgroundColor: HomeDesign.page,
        surfaceTintColor: HomeDesign.page,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: HomeDesign.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.args.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HomeDesign.sectionTitle,
        ),
        actions: [
          if (widget.args.products.isNotEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: HomeDesign.pagePadding),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                ),
                child: Text(
                  l10n.itemsCount(_filteredProducts.length),
                  style: HomeDesign.caption.copyWith(
                    color: HomeDesign.brandGreenDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 4, HomeDesign.pagePadding, 10),
            child: _buildSearchBar(l10n),
          ),
          const Divider(height: 1, color: HomeDesign.line),
          Expanded(child: _buildProductsGrid(l10n)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        style: HomeDesign.body.copyWith(color: HomeDesign.ink, fontSize: 15),
        decoration: InputDecoration(
          hintText: l10n.searchProducts,
          hintStyle: HomeDesign.searchHint,
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(Icons.search_rounded, color: HomeDesign.brandGreenDark),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: HomeDesign.inkMuted),
                  onPressed: _searchController.clear,
                ),
              // The controller's listener filters the list.
              VoiceSearchButton(
                onResult: (text) => _searchController.value = TextEditingValue(
                  text: text,
                  selection: TextSelection.collapsed(offset: text.length),
                ),
              ),
              const ImageSearchButton(),
              const SizedBox(width: 4),
            ],
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            borderSide: BorderSide(color: HomeDesign.searchBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            borderSide: BorderSide(color: HomeDesign.searchBorder, width: 1.3),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            borderSide: BorderSide(color: HomeDesign.brandGreen, width: 1.6),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsGrid(AppLocalizations l10n) {
    if (_filteredProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: HomeDesign.brandGreenSoft, shape: BoxShape.circle),
                child: Icon(Icons.search_off_rounded, size: 34, color: HomeDesign.brandGreen),
              ),
              const SizedBox(height: 12),
              Text(l10n.noProductsFound, textAlign: TextAlign.center, style: HomeDesign.headerStrong),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // 3 products in every row, like the dashboard's product rows.
        gridDelegate: compactProductGridDelegate(constraints.maxWidth - 24),
        itemCount: _filteredProducts.length,
        itemBuilder: (context, index) {
          final product = _filteredProducts[index];
          return CompactProductCard(
            product: product,
            // Products from the Quick dashboard that do not say go in the
            // Quick cart (as before); each product's own flag wins.
            quickFallback: widget.args.isQuickDelivery,
            onTap: () => context.push(
              AppRoutes.productDetails(product.id),
              extra: {
                'inStock': product.canOrder,
                'outOfStockMessage': product.outOfStockMessage,
              },
            ),
          );
        },
      ),
    );
  }
}
