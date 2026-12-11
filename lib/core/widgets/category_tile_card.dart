import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';

/// Colours for one category tile: a two-stop wash and a strong accent.
class CategoryPalette {
  final Color top;
  final Color bottom;
  final Color accent;

  const CategoryPalette(this.top, this.bottom, this.accent);

  static const List<CategoryPalette> all = [
    CategoryPalette(Color(0xFFF1FAEC), Color(0xFFD6F0C8), Color(0xFF0E7A32)), // green
    CategoryPalette(Color(0xFFFFF6EA), Color(0xFFFFDDB5), Color(0xFFD35F00)), // orange
    CategoryPalette(Color(0xFFEEF6FE), Color(0xFFCFE4FA), Color(0xFF1565C0)), // blue
    CategoryPalette(Color(0xFFF6F1FE), Color(0xFFE2D6FA), Color(0xFF6A3FB5)), // purple
    CategoryPalette(Color(0xFFFEF1F4), Color(0xFFFAD4DE), Color(0xFFC2185B)), // pink
    CategoryPalette(Color(0xFFEDF9F7), Color(0xFFC9EEE7), Color(0xFF00796B)), // teal
  ];

  static CategoryPalette of(int index) => all[index % all.length];
}

/// The app's category card: a colour-washed tile with the picture sitting on a
/// white disc, the name below it and, when known, an item-count pill.
///
/// Used by the Categories tab grid and the home "Shop by Category" row so a
/// category looks the same wherever it appears. Sized by its parent: the
/// picture takes whatever height is left after the name.
class CategoryTileCard extends StatefulWidget {
  final String name;
  final String? pictureUrl;
  final int index;
  final VoidCallback onTap;

  /// Shown as a pill under the name; hidden when null.
  final String? countLabel;

  const CategoryTileCard({
    super.key,
    required this.name,
    required this.pictureUrl,
    required this.index,
    required this.onTap,
    this.countLabel,
  });

  static const double radius = 18;

  /// Height for a card [width] wide in a grid: square-ish picture area plus
  /// two lines of name and the count pill.
  static double heightFor(double width, {bool withCount = true}) =>
      width * 0.80 + (withCount ? 64 : 44);

  @override
  State<CategoryTileCard> createState() => _CategoryTileCardState();
}

class _CategoryTileCardState extends State<CategoryTileCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final p = CategoryPalette.of(widget.index);
    const radius = BorderRadius.all(Radius.circular(CategoryTileCard.radius));
    final url = widget.pictureUrl?.trim();
    final hasPicture = url != null && url.isNotEmpty && url != 'null';
    final fallback = Icon(Icons.category_rounded, size: 30, color: p.accent);

    return Semantics(
      button: true,
      label: widget.name,
      excludeSemantics: true,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: p.accent.withOpacity(0.16),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [p.top, p.bottom],
                ),
                borderRadius: radius,
                border: Border.all(color: p.accent.withOpacity(0.14)),
              ),
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: _setPressed,
                splashColor: p.accent.withOpacity(0.12),
                highlightColor: Colors.transparent,
                child: Stack(
                  children: [
                    // Decorative bubbles in the corners.
                    Positioned(
                      top: -18,
                      right: -18,
                      child: _Bubble(size: 58, color: Colors.white.withOpacity(0.55)),
                    ),
                    Positioned(
                      bottom: 30,
                      left: -14,
                      child: _Bubble(size: 30, color: p.accent.withOpacity(0.07)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 10, 8, 9),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Center(
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: p.accent.withOpacity(0.14),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: hasPicture
                                      ? CachedNetworkImage(
                                          imageUrl: url!,
                                          fit: BoxFit.contain,
                                          fadeInDuration: const Duration(milliseconds: 180),
                                          placeholder: (_, __) => const SizedBox.shrink(),
                                          errorWidget: (_, __, ___) => fallback,
                                        )
                                      : fallback,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            widget.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.tileLabel.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: HomeDesign.ink,
                              height: 1.15,
                            ),
                          ),
                          if (widget.countLabel != null) ...[
                            const SizedBox(height: 5),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.85),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  widget.countLabel!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: HomeDesign.caption.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: p.accent,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final Color color;

  const _Bubble({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );
}
