import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/app_spacing.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart'
    show CompactProductCard, discountPercentOf;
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
///   Every row shows exactly 3 cards side by side, like the normal product
///   rows; a row with more products scrolls sideways (3 visible at a time).
/// * `design` picks the frame (premium, hot deals, fresh picks, spotlight,
///   minimal). With no design the section looks like the normal one (plain
///   header, no frame) but still follows rows / products per row.
///
/// Every frame is a soft, light pastel card with its own pattern and badge,
/// so each template looks distinct while the products stay easy to read.
class DesignedProductSection extends StatelessWidget {
  final DashboardSectionModel section;
  final Function(ProductModel)? onProductTap;
  final VoidCallback? onViewAllTap;
  final bool showDeliveryTime;

  /// Draw products with [CompactProductCard], the card of the normal product
  /// rows of the common home, so a designed section matches the other rows.
  final bool compactCards;

  /// Replaces the product card (tests only: real cards need the app's DI).
  @visibleForTesting
  final Widget Function(ProductModel product)? cardBuilder;

  const DesignedProductSection({
    super.key,
    required this.section,
    this.onProductTap,
    this.onViewAllTap,
    this.showDeliveryTime = false,
    this.compactCards = false,
    this.cardBuilder,
  });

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
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compactCards ? HomeDesign.pagePadding : AppSpacing.md,
          ),
          child: _plain(shown),
        );
    }

    // Frames sit a little closer to the screen edge so the 3 cards inside
    // stay about as wide as the cards of a normal product row.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: body,
    );
  }

  // ── Templates ──────────────────────────────────────────────────────────

  /// Premium — "champagne pearl": ivory to soft-gold wash, a gold foil strip
  /// on top, a fine diagonal sheen and a crown badge.
  Widget _premium(List<ProductModel> items) {
    const gold = Color(0xFFE0A526);
    const goldLight = Color(0xFFF7DC8E);
    const bronze = Color(0xFF8A5A00);
    const ink = Color(0xFF3B2A06);
    return _frame(
      wash: const [Color(0xFFFFFDF7), Color(0xFFFFF6E0), Color(0xFFFCEBC2)],
      border: const Color(0xFFF1D58E),
      glow: gold,
      topStrip: const [goldLight, gold, Color(0xFFFFF1C4), gold, goldLight],
      pattern: _StripesPainter(color: gold.withValues(alpha: 0.07), gap: 14, width: 1.2),
      decor: [
        _blob(top: -60, right: -50, size: 190, color: gold, opacity: 0.22),
        _blob(bottom: -70, left: -60, size: 180, color: const Color(0xFFFFE3A3), opacity: 0.35),
        Positioned(
          right: 10,
          top: 8,
          child: Icon(Icons.diamond_outlined, size: 64, color: gold.withValues(alpha: 0.12)),
        ),
      ],
      header: _header(
        icon: Icons.workspace_premium_rounded,
        badge: const [goldLight, gold, Color(0xFFB37A0C)],
        badgeRadius: 12,
        titleColor: ink,
        accent: bronze,
        subtitle: 'Curated luxury, handpicked for you',
        tag: 'PREMIUM',
        tagColors: const [Color(0xFFFFF1C4), goldLight],
        tagInk: const Color(0xFF6B4500),
        tagBorder: gold.withValues(alpha: 0.5),
      ),
      divider: const [Color(0x00E0A526), Color(0x88E0A526), Color(0x00E0A526)],
      items: items,
    );
  }

  /// Hot deals — "coral sunrise": peach to blush wash, soft candy stripes,
  /// a flame badge and an "UP TO x% OFF" tag from the best discount.
  Widget _hotDeals(List<ProductModel> items) {
    const coral = Color(0xFFFF6A45);
    const rose = Color(0xFFF2456B);
    const ink = Color(0xFFB0331A);
    final best = items.map(discountPercentOf).whereType<int>().fold<int>(0, math.max);
    return _frame(
      wash: const [Color(0xFFFFF0E8), Color(0xFFFFF7F3), Color(0xFFFFE9EE)],
      border: const Color(0xFFFFCDBE),
      glow: coral,
      topStrip: const [Color(0xFFFFB199), coral, rose, Color(0xFFFF9AB0)],
      pattern: _StripesPainter(color: coral.withValues(alpha: 0.05), gap: 22, width: 8),
      decor: [
        _blob(top: -50, right: -40, size: 170, color: coral, opacity: 0.2),
        _blob(bottom: -60, left: -50, size: 160, color: rose, opacity: 0.12),
        Positioned(
          right: 8,
          top: 4,
          child: Icon(Icons.bolt_rounded, size: 70, color: coral.withValues(alpha: 0.12)),
        ),
      ],
      header: _header(
        icon: Icons.local_fire_department_rounded,
        badge: const [Color(0xFFFFB36B), coral, rose],
        badgeRadius: 19,
        titleColor: ink,
        accent: ink,
        subtitle: 'Grab them before they are gone',
        tag: best > 0 ? 'UP TO $best% OFF' : 'HOT',
        tagColors: const [coral, rose],
        tagInk: Colors.white,
      ),
      divider: const [Color(0x00FF6A45), Color(0x66FF6A45), Color(0x00F2456B)],
      items: items,
    );
  }

  /// Fresh picks — "mint garden": mint to lime wash, a soft dot pattern,
  /// floating leaves and an organic leaf-shaped corner.
  Widget _freshPicks(List<ProductModel> items) {
    const green = Color(0xFF2DB36F);
    const lime = Color(0xFF9BD84A);
    const ink = Color(0xFF13633D);
    return _frame(
      wash: const [Color(0xFFE9F9F0), Color(0xFFF6FCF2), Color(0xFFFFFFFF)],
      border: const Color(0xFFC4ECD5),
      glow: green,
      radius: const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(14),
        bottomLeft: Radius.circular(14),
        bottomRight: Radius.circular(32),
      ),
      pattern: _DotsPainter(color: green.withValues(alpha: 0.09), spacing: 16, radius: 1.4),
      decor: [
        Positioned(
          right: -14,
          top: -14,
          child: Transform.rotate(
            angle: -0.5,
            child: Icon(Icons.eco_rounded, size: 120, color: green.withValues(alpha: 0.1)),
          ),
        ),
        Positioned(
          left: -18,
          bottom: -16,
          child: Transform.rotate(
            angle: 2.4,
            child: Icon(Icons.spa_rounded, size: 96, color: lime.withValues(alpha: 0.14)),
          ),
        ),
      ],
      header: _header(
        icon: Icons.eco_rounded,
        badge: const [lime, green, Color(0xFF168A52)],
        badgeRadius: 12,
        leafBadge: true,
        titleColor: ink,
        accent: ink,
        subtitle: 'Fresh, handpicked for you',
        tag: 'FRESH',
        tagColors: const [Color(0xFFDDF6E7), Color(0xFFEAF8D2)],
        tagInk: ink,
        tagBorder: green.withValues(alpha: 0.35),
      ),
      divider: const [Color(0x002DB36F), Color(0x552DB36F), Color(0x009BD84A)],
      items: items,
    );
  }

  /// Spotlight — "lavender sky": lavender to sky wash with sparkles, a soft
  /// stage light behind the title and numbered rank tabs on the cards.
  Widget _spotlight(List<ProductModel> items) {
    const violet = Color(0xFF7B5CFF);
    const sky = Color(0xFF3FA8F5);
    const pink = Color(0xFFFF8DC7);
    const ink = Color(0xFF3F2BA8);
    return _frame(
      wash: const [Color(0xFFF2EDFF), Color(0xFFF8F6FF), Color(0xFFEAF5FF)],
      border: const Color(0xFFD9CFFF),
      glow: violet,
      pattern: _SparklePainter(colors: [
        violet.withValues(alpha: 0.18),
        sky.withValues(alpha: 0.2),
        pink.withValues(alpha: 0.22),
      ]),
      decor: [
        // Stage light falling from the top centre.
        Positioned(
          top: -90,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Container(
                width: 300,
                height: 200,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Colors.white.withValues(alpha: 0.9), Colors.white.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
        ),
        _blob(bottom: -60, right: -50, size: 170, color: sky, opacity: 0.16),
        _blob(top: 30, left: -60, size: 150, color: pink, opacity: 0.12),
      ],
      header: _header(
        icon: Icons.auto_awesome_rounded,
        badge: const [pink, violet, sky],
        badgeRadius: 19,
        titleColor: ink,
        accent: ink,
        subtitle: 'Top picks in the spotlight',
        tag: 'TRENDING',
        tagColors: const [violet, sky],
        tagInk: Colors.white,
      ),
      divider: const [Color(0x007B5CFF), Color(0x557B5CFF), Color(0x003FA8F5)],
      items: items,
      rankColors: const [violet, sky],
    );
  }

  /// Minimal — "paper white": a clean white card, a thin theme gradient line
  /// on top, a faint dot grid and an accent bar beside the title.
  Widget _minimal(List<ProductModel> items) {
    final brand = HomeDesign.brandGreen;
    final accent = HomeDesign.orange;
    return _frame(
      wash: [Colors.white, Colors.white, _tint(brand, 0.97)],
      border: HomeDesign.line,
      glow: Colors.black,
      glowStrength: 0.05,
      topStrip: [_tint(brand, 0.3), _tint(accent, 0.3)],
      topStripHeight: 3,
      pattern: _DotsPainter(color: Colors.black.withValues(alpha: 0.035), spacing: 14, radius: 1),
      header: _header(
        titleColor: HomeDesign.ink,
        accent: HomeDesign.brandGreenDark,
        subtitle: 'Simply the good stuff',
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
  /// a soft [glow] shadow, an optional [pattern], [topStrip] and background
  /// [decor] behind the content.
  Widget _frame({
    required List<Color> wash,
    required Color border,
    required Color glow,
    required Widget header,
    required List<ProductModel> items,
    List<Widget> decor = const [],
    CustomPainter? pattern,
    List<Color>? topStrip,
    double topStripHeight = 4,
    List<Color>? divider,
    List<Color>? rankColors,
    double glowStrength = 0.14,
    BorderRadius radius = const BorderRadius.all(Radius.circular(22)),
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: wash,
        ),
        borderRadius: radius,
        border: Border.all(color: border, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: glow.withValues(alpha: glowStrength),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (pattern != null)
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: pattern)),
            ),
          ...decor,
          if (topStrip != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topStripHeight,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(colors: topStrip)),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(10, topStrip != null ? 16 : 14, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                if (divider != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(gradient: LinearGradient(colors: divider)),
                  ),
                  const SizedBox(height: 10),
                ] else
                  const SizedBox(height: 12),
                _rowsOf(items, rankColors: rankColors),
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
              colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header({
    IconData? icon,
    List<Color>? badge,
    double badgeRadius = 19,
    bool leafBadge = false,
    required Color titleColor,
    required Color accent,
    String? subtitle,
    String? tag,
    List<Color>? tagColors,
    Color? tagInk,
    Color? tagBorder,
    bool accentBar = false,
    bool plainViewAll = false,
  }) {
    final badgeShape = leafBadge
        ? const BorderRadius.only(
            topLeft: Radius.circular(19),
            bottomRight: Radius.circular(19),
            topRight: Radius.circular(6),
            bottomLeft: Radius.circular(6),
          )
        : BorderRadius.circular(badgeRadius);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (accentBar)
          Container(
            width: 4,
            height: subtitle != null ? 34 : 22,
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
              borderRadius: badgeShape,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: badge ?? [accent, accent],
              ),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: (badge?.last ?? accent).withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              // Small tag chip above the title ("PREMIUM", "UP TO 40% OFF").
              // It sits on its own line so it never squeezes the title or
              // overflows on narrow screens / large text.
              if (tag != null) ...[
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: tagColors ?? [accent, accent]),
                          borderRadius: BorderRadius.circular(20),
                          border: tagBorder != null ? Border.all(color: tagBorder, width: 0.8) : null,
                        ),
                        child: Text(
                          tag,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: tagInk ?? Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
              ],
              Text(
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
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: accent.withValues(alpha: 0.75),
                  ),
                ),
            ],
          ),
        ),
        if (onViewAllTap != null) ...[
          const SizedBox(width: 6),
          plainViewAll ? _plainViewAll(accent) : _viewAllPill(accent),
        ],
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
      color: Colors.white.withValues(alpha: 0.92),
      elevation: 0,
      shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.22))),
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
    final custom = cardBuilder;
    if (custom != null) return custom(product);
    if (compactCards) {
      return CompactProductCard(
        product: product,
        onTap: () => onProductTap?.call(product),
      );
    }
    return ProductCard(
      product: product,
      showDeliveryTime: showDeliveryTime,
      onTap: () => onProductTap?.call(product),
    );
  }

  /// [card] with a small "#[rank]" tab on its left edge (spotlight).
  Widget _ranked(Widget card, int rank, List<Color> colors) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: card),
        Positioned(
          left: 0,
          top: 32,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 2, 7, 2),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '#$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// [items] split into rows of `itemsPerRow`. Each row shows 3 cards; a
  /// longer row is a carousel. With [rankColors] cards get "#n" rank tabs.
  Widget _rowsOf(List<ProductModel> items, {List<Color>? rankColors}) {
    final perRow = _perRow;
    final rows = <List<ProductModel>>[];
    for (var i = 0; i < items.length; i += perRow) {
      rows.add(items.skip(i).take(perRow).toList());
    }
    final rankOf = Map<ProductModel, int>.identity();
    for (var i = 0; i < items.length; i++) {
      rankOf[items[i]] = i + 1;
    }

    Widget build(ProductModel p) {
      final card = _card(p);
      if (rankColors == null) return card;
      return _ranked(card, rankOf[p] ?? 1, rankColors);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Same spacing as the normal product rows.
        final spacing = compactCards ? 8.0 : 10.0;
        // Exactly 3 whole cards are visible, like every other product row;
        // a longer row scrolls sideways to show the rest.
        const visible = HomeDesign.productsPerRow;
        final scrolls = perRow > visible;
        final itemWidth = ((constraints.maxWidth - spacing * (visible - 1)) / visible)
            .clamp(60.0, 400.0);
        final itemHeight = compactCards
            ? CompactProductCard.heightFor(itemWidth)
            // Image area follows the card width; the rest (name, rating,
            // price, optional delivery chip) is a fixed amount of text.
            : itemWidth * 0.95 + 112 + (showDeliveryTime ? 22 : 0);

        return Column(
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) SizedBox(height: spacing),
              _CarouselRow(
                products: rows[r],
                itemWidth: itemWidth,
                itemHeight: itemHeight,
                spacing: spacing,
                scrolls: scrolls,
                // One row can slowly advance by itself, like a banner.
                autoPlay: scrolls && _rows == 1,
                builder: build,
              ),
            ],
          ],
        );
      },
    );
  }
}

// ── Background patterns ──────────────────────────────────────────────────

/// Diagonal stripes ([width] thick, [gap] apart).
class _StripesPainter extends CustomPainter {
  final Color color;
  final double gap;
  final double width;

  const _StripesPainter({required this.color, required this.gap, required this.width});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final step = gap + width;
    for (var x = -size.height; x < size.width; x += step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) =>
      old.color != color || old.gap != gap || old.width != width;
}

/// A regular grid of small dots.
class _DotsPainter extends CustomPainter {
  final Color color;
  final double spacing;
  final double radius;

  const _DotsPainter({required this.color, required this.spacing, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.color != color || old.spacing != spacing || old.radius != radius;
}

/// Small four-point sparkles at fixed spots (same on every build).
class _SparklePainter extends CustomPainter {
  final List<Color> colors;

  const _SparklePainter({required this.colors});

  // Relative x, y and size of each sparkle.
  static const _spots = [
    [0.08, 0.06, 7.0],
    [0.36, 0.03, 5.0],
    [0.62, 0.09, 8.0],
    [0.92, 0.18, 6.0],
    [0.04, 0.42, 5.0],
    [0.97, 0.52, 7.0],
    [0.5, 0.97, 6.0],
    [0.15, 0.94, 8.0],
    [0.82, 0.93, 5.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;
    for (var i = 0; i < _spots.length; i++) {
      final s = _spots[i];
      final c = Offset(s[0] * size.width, s[1] * size.height);
      final r = s[2];
      final w = r * 0.28;
      final path = Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx + w * 0.3, c.dy - w * 0.3, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx + w * 0.3, c.dy + w * 0.3, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx - w * 0.3, c.dy + w * 0.3, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx - w * 0.3, c.dy - w * 0.3, c.dx, c.dy - r)
        ..close();
      canvas.drawPath(path, Paint()..color = colors[i % colors.length]);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.colors != colors;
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
                Container(color: Colors.black.withValues(alpha: 0.12)),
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
