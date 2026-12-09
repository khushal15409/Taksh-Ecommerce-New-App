import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/product/domain/entities/category.dart';

String? _pictureOf(Category c) {
  final icon = c.iconUrl?.trim() ?? '';
  if (icon.isNotEmpty && icon != 'null') return icon;
  final image = c.imageUrl?.trim() ?? '';
  return image.isNotEmpty && image != 'null' ? image : null;
}

class _CategoryPicture extends StatelessWidget {
  final Category category;
  final double size;

  const _CategoryPicture({required this.category, required this.size});

  @override
  Widget build(BuildContext context) {
    final url = _pictureOf(category);
    if (url == null) {
      return Icon(Icons.category_rounded, size: size * 0.6, color: HomeDesign.brandGreen);
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorWidget: (_, __, ___) => Icon(Icons.category_rounded, size: size * 0.6, color: HomeDesign.brandGreen),
    );
  }
}

/// Top strip under the hero tiles: one icon tile per category, scrolling
/// sideways, with page dots below.
class CategoryStrip extends StatefulWidget {
  final List<Category> categories;
  final ValueChanged<Category> onTap;

  const CategoryStrip({super.key, required this.categories, required this.onTap});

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
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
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
              return SizedBox(
                width: _tileWidth,
                child: InkWell(
                  onTap: () => widget.onTap(c),
                  borderRadius: HomeDesign.tileRadius,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      Container(
                        width: 56,
                        height: 56,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: HomeDesign.tint(i),
                          shape: BoxShape.circle,
                          border: Border.all(color: HomeDesign.line),
                          boxShadow: HomeDesign.softShadow,
                        ),
                        child: _CategoryPicture(category: c, size: 36),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.tileLabel.copyWith(fontSize: 10.5, fontWeight: FontWeight.w800),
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

/// "Shop by Category": pale cards with the picture above the name.
class CategoryCardsRow extends StatelessWidget {
  final List<Category> categories;
  final ValueChanged<Category> onTap;

  const CategoryCardsRow({super.key, required this.categories, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // Bottom room so the card shadow is not clipped by the list.
        padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 2, HomeDesign.pagePadding, 12),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: HomeDesign.itemGap),
        itemBuilder: (context, i) {
          final c = categories[i];
          return Container(
            decoration: const BoxDecoration(
              borderRadius: HomeDesign.cardRadius,
              boxShadow: [BoxShadow(color: Color(0x12000000), blurRadius: 14, offset: Offset(0, 5))],
            ),
            child: Material(
              color: Colors.white,
              borderRadius: HomeDesign.cardRadius,
              child: InkWell(
                onTap: () => onTap(c),
                borderRadius: HomeDesign.cardRadius,
                child: Ink(
                  width: 98,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: HomeDesign.cardRadius,
                    border: Border.all(color: HomeDesign.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: HomeDesign.tint(i),
                            borderRadius: const BorderRadius.all(Radius.circular(12)),
                          ),
                          child: Center(child: _CategoryPicture(category: c, size: 52)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: HomeDesign.tileLabel.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
