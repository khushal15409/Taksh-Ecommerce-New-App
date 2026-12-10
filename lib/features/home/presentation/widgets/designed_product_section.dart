import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/app_spacing.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home/data/models/dashboard_section_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/product_card.dart';

/// Template keys an admin can pick for a dashboard section.
class SectionDesign {
  SectionDesign._();

  static const premium = 'premium';
  static const hotDeals = 'hot_deals';
  static const freshPicks = 'fresh_picks';
  static const spotlight = 'spotlight';
  static const minimal = 'minimal';

  static const all = {premium, hotDeals, freshPicks, spotlight, minimal};

  /// True when [design] is one of the known templates (unknown keys fall back
  /// to the normal product row, so a newer admin never breaks an older app).
  static bool isKnown(String? design) => design != null && all.contains(design);

  /// True when the section should be drawn by [DesignedProductSection]: it has
  /// a template, or the admin set a rows / products-per-row layout for it.
  static bool usesLayout(DashboardSectionModel section) =>
      isKnown(section.design) ||
      section.rows != null ||
      section.itemsPerRow != null;
}

/// A dashboard section drawn from the admin's layout settings.
///
/// * `rows` x `itemsPerRow` (up to 10 x 10) decide how many products show.
///   Every row is a horizontal carousel when it holds more products than fit
///   on screen, so even 10 per row stays readable.
/// * `design` picks the frame (premium, hot deals, ...). With no design the
///   section looks like the normal one (plain header, no frame) but still
///   follows rows / products per row.
///
/// Every frame is a light wash made from the active App Theme (brand colour
/// and accent mixed with white), so the templates follow the theme the admin
/// picks and always stay soft and readable.
class DesignedProductSection extends StatelessWidget {
  final DashboardSectionModel section;
  final Function(ProductModel)? onProductTap;
  final VoidCallback? onViewAllTap;
  final bool showDeliveryTime;

  const DesignedProductSection({
    super.key,
    required this.section,
    this.onProductTap,
    this.onViewAllTap,
    this.showDeliveryTime = false,
  });

  /// Warm gold used (lightly) by the premium frame on every theme.
  static const _gold = Color(0xFFF2B33D);

  bool get _hasDesign => SectionDesign.isKnown(section.design);

  // Every product row shows 3 cards side by side. An admin "items per row"
  // below 3 is treated as 3; above 3 the row scrolls sideways (3 visible).
  int get _perRow => (section.itemsPerRow ?? HomeDesign.productsPerRow)
      .clamp(HomeDesign.productsPerRow, 10);
  int get _rows => (section.rows ?? (_hasDesign ? 2 : 1)).clamp(1, 10);

  /// [c] mixed with white: 0 = [c], 1 = white.
  static Color _tint(Color c, double t) => Color.lerp(c, Colors.white, t)!;

  @override
  Widget build(BuildContext context) {
    final products = section.products;
    if (products.isEmpty) return const SizedBox.shrink();

    final shown = products.take(_rows * _perRow).toList();

    final Widget body;
    switch (section.design) {
      case SectionDesign.premium:
        body = _premium(shown);
      case SectionDesign.hotDeals:
        body = _hotDeals(shown);
      case SectionDesign.freshPicks:
        body = _freshPicks(shown);
      case SectionDesign.spotlight:
        body = _spotlight(shown);
      case SectionDesign.minimal:
        body = _minimal(shown);
      default:
        body = _plain(shown);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: body,
    );
  }

  // ── Templates ──────────────────────────────────────────────────────────

  /// Premium: pearl-white card with a soft brand + gold glow and a crown.
  Widget _premium(List<ProductModel> items) {
    final brand = HomeDesign.brandGreen;
    final deep = HomeDesign.brandGreenDark;
    return _frame(
      wash: [_tint(brand, 0.9), Colors.white, _tint(_gold, 0.86)],
      border: _tint(_gold, 0.45),
      glow: _gold,
      decor: [
        _blob(top: -50, right: -40, size: 170, color: _gold, opacity: 0.22),
        _blob(bottom: -60, left: -50, size: 160, color: brand, opacity: 0.12),
        Positioned(
          right: 12,
          top: 6,
          child: Icon(
            Icons.workspace_premium_rounded,
            size: 70,
            color: _gold.withOpacity(0.14),
          ),
        ),
      ],
      header: _header(
        icon: Icons.workspace_premium_rounded,
        badge: [_tint(_gold, 0.1), _gold, deep],
        titleColor: deep,
        accent: deep,
        subtitle: 'Handpicked premium picks',
        tag: 'PREMIUM',
        tagColors: [_tint(_gold, 0.15), _tint(_gold, 0.35)],
        tagInk: const Color(0xFF6B4500),
      ),
      items: items,
    );
  }

  /// Hot deals: a soft peach wash from the theme accent with a fire badge.
  Widget _hotDeals(List<ProductModel> items) {
    final accent = HomeDesign.orange;
    final accentDark = HomeDesign.orangeDark;
    return _frame(
      wash: [_tint(accent, 0.84), _tint(accent, 0.93), Colors.white],
      border: _tint(accent, 0.6),
      glow: accent,
      decor: [
        _blob(top: -46, right: -36, size: 160, color: accent, opacity: 0.2),
        _blob(
          bottom: -50,
          left: -40,
          size: 130,
          color: HomeDesign.discountRed,
          opacity: 0.07,
        ),
        Positioned(
          right: 10,
          top: 4,
          child: Icon(
            Icons.local_fire_department_rounded,
            size: 66,
            color: accent.withOpacity(0.12),
          ),
        ),
      ],
      header: _header(
        icon: Icons.local_fire_department_rounded,
        badge: [_tint(accent, 0.2), accent, accentDark],
        titleColor: accentDark,
        accent: accentDark,
        subtitle: 'Grab them before they are gone',
        tag: 'HOT',
        tagColors: [accent, HomeDesign.discountRed],
        tagInk: Colors.white,
      ),
      items: items,
    );
  }

  /// Fresh picks: airy brand-tinted wash with floating leaves.
  Widget _freshPicks(List<ProductModel> items) {
    final brand = HomeDesign.brandGreen;
    final deep = HomeDesign.brandGreenDark;
    return _frame(
      wash: [_tint(brand, 0.82), _tint(brand, 0.92), Colors.white],
      border: _tint(brand, 0.65),
      glow: brand,
      decor: [
        Positioned(
          right: -10,
          top: -8,
          child: Icon(
            Icons.eco_rounded,
            size: 110,
            color: brand.withOpacity(0.1),
          ),
        ),
        Positioned(
          left: -14,
          bottom: -12,
          child: Icon(
            Icons.eco_rounded,
            size: 80,
            color: brand.withOpacity(0.07),
          ),
        ),
      ],
      header: _header(
        icon: Icons.eco_rounded,
        badge: [_tint(brand, 0.25), brand, deep],
        titleColor: deep,
        accent: deep,
        subtitle: 'Fresh, handpicked for you',
      ),
      items: items,
    );
  }

  /// Spotlight: the first product big on a light brand-to-accent wash.
  Widget _spotlight(List<ProductModel> items) {
    final brand = HomeDesign.brandGreen;
    final accent = HomeDesign.orange;
    final first = items.first;
    final rest = items.skip(1).toList();
    return _frame(
      wash: [_tint(brand, 0.9), Colors.white, _tint(accent, 0.9)],
      border: _tint(brand, 0.7),
      glow: brand,
      decor: [
        _blob(top: -40, left: -40, size: 150, color: brand, opacity: 0.14),
        _blob(top: 120, right: -50, size: 170, color: accent, opacity: 0.14),
      ],
      header: _header(
        icon: Icons.auto_awesome_rounded,
        badge: [accent, brand],
        titleColor: HomeDesign.ink,
        accent: HomeDesign.brandGreenDark,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The first product gets a full-width, taller card with a glow.
          Container(
            height: 260,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_tint(brand, 0.35), _tint(accent, 0.35)],
              ),
              boxShadow: [
                BoxShadow(
                  color: brand.withOpacity(0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: _card(first)),
                  Positioned(
                    left: 0,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 4, 12, 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [brand, accent]),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, size: 12, color: Colors.white),
                          SizedBox(width: 3),
                          Text(
                            'FEATURED',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 12),
            _rowsOf(rest),
          ],
        ],
      ),
    );
  }

  /// Minimal: a clean white card with a theme-coloured accent bar.
  Widget _minimal(List<ProductModel> items) {
    final brand = HomeDesign.brandGreen;
    return _frame(
      wash: [Colors.white.withOpacity(0.96), _tint(brand, 0.96)],
      border: HomeDesign.line,
      glow: brand,
      glowStrength: 0.08,
      radius: 20,
      header: _header(
        titleColor: HomeDesign.ink,
        accent: HomeDesign.brandGreenDark,
        accentBar: true,
      ),
      items: items,
    );
  }

  /// No design picked: the normal section look (plain header, no frame).
  Widget _plain(List<ProductModel> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(
          titleColor: AppColors.black,
          accent: AppColors.black,
          plainViewAll: true,
        ),
        const SizedBox(height: 10),
        _rowsOf(items),
      ],
    );
  }

  // ── Building blocks ────────────────────────────────────────────────────

  /// The light card every template sits in: [wash] gradient, thin [border],
  /// a soft [glow] shadow and optional background [decor] behind the content.
  Widget _frame({
    required List<Color> wash,
    required Color border,
    required Color glow,
    required Widget header,
    List<ProductModel>? items,
    Widget? content,
    List<Widget> decor = const [],
    double glowStrength = 0.14,
    double radius = 22,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: wash,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: glow.withOpacity(glowStrength),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          ...decor,
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 12),
                content ?? _rowsOf(items ?? const []),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A soft round glow placed in a frame's background.
  Widget _blob({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required Color color,
    required double opacity,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color.withOpacity(opacity), color.withOpacity(0)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header({
    IconData? icon,
    List<Color>? badge,
    required Color titleColor,
    required Color accent,
    String? subtitle,
    String? tag,
    List<Color>? tagColors,
    Color? tagInk,
    bool accentBar = false,
    bool plainViewAll = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (accentBar)
          Container(
            width: 4,
            height: 22,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [HomeDesign.brandGreen, HomeDesign.orange],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else if (icon != null) ...[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: badge ?? [accent, accent],
              ),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: (badge?.last ?? accent).withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      section.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  if (tag != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: tagColors ?? [accent, accent],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: tagInk ?? Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: accent.withOpacity(0.8),
                  ),
                ),
            ],
          ),
        ),
        if (onViewAllTap != null)
          plainViewAll ? _plainViewAll(accent) : _viewAllPill(accent),
      ],
    );
  }

  /// The normal "View All >" text link.
  Widget _plainViewAll(Color color) {
    return InkWell(
      onTap: onViewAllTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'View All',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.arrow_forward_ios_rounded, size: 12, color: color),
          ],
        ),
      ),
    );
  }

  /// A white pill "View All" used on the designed frames.
  Widget _viewAllPill(Color color) {
    return Material(
      color: Colors.white.withOpacity(0.9),
      shape: StadiumBorder(side: BorderSide(color: color.withOpacity(0.22))),
      child: InkWell(
        onTap: onViewAllTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 6, 8, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View All',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(width: 3),
              Icon(Icons.arrow_forward_ios_rounded, size: 10, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(ProductModel product) {
    return ProductCard(
      product: product,
      showDeliveryTime: showDeliveryTime,
      onTap: () => onProductTap?.call(product),
    );
  }

  /// [items] split into rows of `itemsPerRow`. Each row is a carousel.
  Widget _rowsOf(List<ProductModel> items) {
    final perRow = _perRow;
    final rows = <List<ProductModel>>[];
    for (var i = 0; i < items.length; i += perRow) {
      rows.add(items.skip(i).take(perRow).toList());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        // 3 cards are visible at once; a longer row scrolls sideways
        // (with a peek of the next card) so 10 per row stays readable.
        const visible = HomeDesign.productsPerRow;
        final scrolls = perRow > visible;
        final itemWidth =
            (constraints.maxWidth - spacing * (visible - 1)) /
            (scrolls ? visible + 0.3 : visible);
        // Image area follows the card width; the rest (name, rating, price,
        // optional delivery chip) is a fixed amount of text.
        final itemHeight = itemWidth * 0.95 + 112 + (showDeliveryTime ? 22 : 0);

        return Column(
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) const SizedBox(height: spacing),
              _CarouselRow(
                products: rows[r],
                itemWidth: itemWidth,
                itemHeight: itemHeight,
                spacing: spacing,
                scrolls: scrolls,
                // One row can slowly advance by itself, like a banner.
                autoPlay: scrolls && _rows == 1,
                builder: _card,
              ),
            ],
          ],
        );
      },
    );
  }
}


/// One row of product cards. When [scrolls] it is a horizontal carousel with a
/// thin progress bar (and optional auto-advance); otherwise a plain row.
class _CarouselRow extends StatefulWidget {
  final List<ProductModel> products;
  final double itemWidth;
  final double itemHeight;
  final double spacing;
  final bool scrolls;
  final bool autoPlay;
  final Widget Function(ProductModel) builder;

  const _CarouselRow({
    required this.products,
    required this.itemWidth,
    required this.itemHeight,
    required this.spacing,
    required this.scrolls,
    required this.autoPlay,
    required this.builder,
  });

  @override
  State<_CarouselRow> createState() => _CarouselRowState();
}

class _CarouselRowState extends State<_CarouselRow> {
  final ScrollController _controller = ScrollController();
  Timer? _timer;
  DateTime _lastTouch = DateTime.fromMillisecondsSinceEpoch(0);
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    if (widget.autoPlay) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) => _advance());
    }
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final max = _controller.position.maxScrollExtent;
    final value = max <= 0 ? 0.0 : (_controller.offset / max).clamp(0.0, 1.0);
    if ((value - _progress).abs() > 0.01) setState(() => _progress = value);
  }

  void _advance() {
    if (!mounted || !_controller.hasClients) return;
    // Leave it alone for a while after the user touched it.
    if (DateTime.now().difference(_lastTouch) < const Duration(seconds: 8)) {
      return;
    }
    final step = widget.itemWidth + widget.spacing;
    final max = _controller.position.maxScrollExtent;
    final next = _controller.offset + step;
    _controller.animateTo(
      next >= max - 4 ? 0 : next,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.products;

    if (!widget.scrolls) {
      return SizedBox(
        height: widget.itemHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) SizedBox(width: widget.spacing),
              SizedBox(width: widget.itemWidth, child: widget.builder(list[i])),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: widget.itemHeight,
          child: Listener(
            onPointerDown: (_) => _lastTouch = DateTime.now(),
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: list.length,
              separatorBuilder: (_, __) => SizedBox(width: widget.spacing),
              itemBuilder: (context, index) => SizedBox(
                width: widget.itemWidth,
                child: widget.builder(list[index]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Progress bar: how far along the row the user is.
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            width: 56,
            height: 3,
            child: Stack(
              children: [
                Container(color: Colors.black.withOpacity(0.12)),
                Align(
                  alignment: Alignment(_progress * 2 - 1, 0),
                  child: Container(
                    width: 22,
                    color: HomeDesign.brandGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
