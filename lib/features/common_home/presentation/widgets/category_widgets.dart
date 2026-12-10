import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/category_tile_card.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/category.dart';

String? _pictureOf(Category c) {
  final icon = c.iconUrl?.trim() ?? '';
  if (icon.isNotEmpty && icon != 'null') return icon;
  final image = c.imageUrl?.trim() ?? '';
  return image.isNotEmpty && image != 'null' ? image : null;
}

/// Category picture filling a circle, with a thin ring in the theme's colour
/// and a soft shadow (the dashboard's category strip).
class _RoundCategoryPicture extends StatelessWidget {
  final Category category;
  final double size;

  /// Drawn with a stronger brand-to-accent ring (the open category).
  final bool selected;

  const _RoundCategoryPicture({required this.category, required this.size, this.selected = false});

  @override
  Widget build(BuildContext context) {
    // A photo fills a circle best, so the category image comes first here.
    final image = category.imageUrl?.trim() ?? '';
    final url = image.isNotEmpty && image != 'null' ? image : _pictureOf(category);
    final fallback = ColoredBox(
      color: HomeDesign.brandGreenSoft,
      child: Center(child: Icon(Icons.category_rounded, size: size * 0.5, color: HomeDesign.brandGreen)),
    );
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(selected ? 2.6 : 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: selected
              ? [HomeDesign.brandGreen, HomeDesign.orange]
              : [
                  HomeDesign.brandGreen.withValues(alpha: 0.55),
                  HomeDesign.brandGreen.withValues(alpha: 0.12),
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: HomeDesign.brandGreen.withValues(alpha: selected ? 0.3 : 0.16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: ClipOval(
          child: url == null
              ? fallback
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => ColoredBox(color: HomeDesign.brandGreenSoft),
                  errorWidget: (_, __, ___) => fallback,
                ),
        ),
      ),
    );
  }
}

/// Top strip under the hero tiles: one icon tile per category, scrolling
/// sideways, with page dots below.
class CategoryStrip extends StatefulWidget {
  final List<Category> categories;
  final ValueChanged<Category> onTap;

  /// The open category (product listing): highlighted and scrolled into view.
  final int? selectedId;

  const CategoryStrip({super.key, required this.categories, required this.onTap, this.selectedId});

  @override
  State<CategoryStrip> createState() => _CategoryStripState();
}

class _CategoryStripState extends State<CategoryStrip> {
  static const double _tileWidth = 66;
  static const double _gap = 6;
  final _controller = ScrollController();
  double _progress = 0;
  double _visibleShare = 1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelected();
      _update();
    });
  }

  /// Brings the selected category into view (roughly centred).
  void _scrollToSelected() {
    if (!mounted || !_controller.hasClients || widget.selectedId == null) return;
    final index = widget.categories.indexWhere((c) => c.id == widget.selectedId);
    if (index <= 0) return;
    final pos = _controller.position;
    final target = HomeDesign.pagePadding + index * (_tileWidth + _gap) - (pos.viewportDimension - _tileWidth) / 2;
    _controller.jumpTo(target.clamp(0.0, pos.maxScrollExtent));
  }

  void _update() {
    if (!_controller.hasClients || !mounted) return;
    final pos = _controller.position;
    final total = pos.maxScrollExtent + pos.viewportDimension;
    setState(() {
      _progress = pos.maxScrollExtent <= 0 ? 0 : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
      _visibleShare = total <= 0 ? 1 : (pos.viewportDimension / total).clamp(0.0, 1.0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 96,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
            itemCount: widget.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: _gap),
            itemBuilder: (context, i) {
              final c = widget.categories[i];
              final selected = c.id == widget.selectedId;
              return SizedBox(
                width: _tileWidth,
                child: InkWell(
                  onTap: () => widget.onTap(c),
                  borderRadius: HomeDesign.tileRadius,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      // Round picture: the image fills a circle.
                      _RoundCategoryPicture(category: c, size: 58, selected: selected),
                      const SizedBox(height: 5),
                      Text(
                        c.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.tileLabel.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: selected ? HomeDesign.brandGreenDark : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_visibleShare < 0.98) ...[
          const SizedBox(height: 2),
          _ScrollDots(progress: _progress, share: _visibleShare),
        ],
      ],
    );
  }
}

/// Two short bars: a dark one that slides with the scroll over a light track.
class _ScrollDots extends StatelessWidget {
  final double progress;
  final double share;

  const _ScrollDots({required this.progress, required this.share});

  @override
  Widget build(BuildContext context) {
    const track = 48.0;
    final thumb = (track * share).clamp(22.0, track);
    return Container(
      width: track,
      height: 6,
      decoration: BoxDecoration(color: HomeDesign.line, borderRadius: BorderRadius.circular(4)),
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(left: (track - thumb) * progress),
        child: Container(
          width: thumb,
          height: 6,
          decoration: BoxDecoration(color: HomeDesign.brandGreen, borderRadius: BorderRadius.circular(4)),
        ),
      ),
    );
  }
}

/// "Shop by Category": the shared [CategoryTileCard] in a sideways row.
class CategoryCardsRow extends StatelessWidget {
  final List<Category> categories;
  final ValueChanged<Category> onTap;

  const CategoryCardsRow({super.key, required this.categories, required this.onTap});

  static const double _cardWidth = 100;

  @override
  Widget build(BuildContext context) {
    // Top/bottom room so the press animation and coloured shadow are not clipped.
    const padTop = 4.0;
    const padBottom = 14.0;
    return SizedBox(
      height: CategoryTileCard.heightFor(_cardWidth, withCount: false) + padTop + padBottom,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, padTop, HomeDesign.pagePadding, padBottom),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
        itemBuilder: (context, i) {
          final c = categories[i];
          return SizedBox(
            width: _cardWidth,
            child: CategoryTileCard(
              name: c.name,
              pictureUrl: _pictureOf(c),
              index: i,
              onTap: () => onTap(c),
            ),
          );
        },
      ),
    );
  }
}
