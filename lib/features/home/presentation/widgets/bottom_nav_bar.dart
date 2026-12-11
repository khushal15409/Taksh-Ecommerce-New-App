import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Bottom navigation of the main screens: a floating rounded dock in the
/// theme's colours.
///
/// - The selected tab sits in a gradient bubble that slides from tab to tab,
///   with a small glowing bar above it.
/// - Tabs: Home, Categories, Orders, Shops, Services, Profile. Cart is not a
///   tab any more (it opens from the home header's cart icon); its raised
///   middle button is kept below, unused, to bring back easily.
/// - Same inputs as before ([currentIndex], [onTap], [cartItemCount]). The
///   order of the tabs must match MainShell's _navItems.
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartItemCount;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartItemCount = 0,
  });

  static const double _barHeight = 66;
  static const double _lift = 16;
  /// The raised cart button's slot; -1 as Cart is not in the menu.
  static const int _cartIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? Theme.of(context).colorScheme.surface : Colors.white;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final items = <_NavSpec>[
      _NavSpec(Icons.home_outlined, Icons.home_rounded, l10n.homeTab),
      _NavSpec(Icons.grid_view_outlined, Icons.grid_view_rounded, l10n.categoriesTab),
      // _NavSpec(Icons.shopping_bag_outlined, Icons.shopping_bag_rounded, l10n.cartTab),
      _NavSpec(Icons.receipt_long_outlined, Icons.receipt_long_rounded, l10n.ordersTab),
      _NavSpec(Icons.storefront_outlined, Icons.storefront_rounded, l10n.homeShopTitle),
      _NavSpec(Icons.home_repair_service_outlined, Icons.home_repair_service_rounded, l10n.homeServicesTitle),
      _NavSpec(Icons.person_outline_rounded, Icons.person_rounded, l10n.profileTab),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, (bottomInset > 0 ? bottomInset : 10)),
      child: SizedBox(
        height: _barHeight + _lift,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slot = constraints.maxWidth / items.length;
            // -1: the screen shown is not a tab (e.g. Cart): no tab is lit.
            final selected = currentIndex.clamp(-1, items.length - 1);
            final showBubble = selected >= 0 && selected != _cartIndex;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // The dock.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _barHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: HomeDesign.brandGreen.withValues(alpha: isDark ? 0.25 : 0.10)),
                      boxShadow: [
                        BoxShadow(
                          color: HomeDesign.brandGreen.withValues(alpha: isDark ? 0.10 : 0.16),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                // Sliding glow bar + bubble behind the selected tab.
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  left: slot * (selected < 0 ? 0 : selected) + (slot - 26) / 2,
                  bottom: _barHeight - 4,
                  width: 26,
                  height: 4,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: showBubble ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: LinearGradient(colors: [HomeDesign.ctaLight, HomeDesign.brandGreen]),
                        boxShadow: [
                          BoxShadow(color: HomeDesign.brandGreen.withValues(alpha: 0.5), blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  left: slot * (selected < 0 ? 0 : selected) + (slot - 42) / 2,
                  bottom: _barHeight - 42,
                  width: 42,
                  height: 34,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: showBubble ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [HomeDesign.ctaLight, HomeDesign.brandGreen],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: HomeDesign.brandGreen.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // The tabs.
                Positioned.fill(
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: i == _cartIndex
                              ? _CartButton(
                                  spec: items[i],
                                  selected: selected == i,
                                  count: cartItemCount,
                                  barHeight: _barHeight,
                                  isDark: isDark,
                                  onTap: () => onTap(i),
                                )
                              : _NavTab(
                                  spec: items[i],
                                  selected: selected == i,
                                  barHeight: _barHeight,
                                  isDark: isDark,
                                  onTap: () => onTap(i),
                                ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavSpec {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavSpec(this.icon, this.activeIcon, this.label);
}

class _NavTab extends StatelessWidget {
  final _NavSpec spec;
  final bool selected;
  final double barHeight;
  final bool isDark;
  final VoidCallback onTap;

  const _NavTab({
    required this.spec,
    required this.selected,
    required this.barHeight,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final idle = isDark ? Colors.grey[400]! : HomeDesign.inkMuted;
    final active = isDark ? const Color(0xFF7ED69A) : HomeDesign.brandGreen;

    return Semantics(
      button: true,
      selected: selected,
      label: spec.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: barHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 34,
                    child: Center(
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        scale: selected ? 1.08 : 1,
                        child: Icon(
                          selected ? spec.activeIcon : spec.icon,
                          size: 23,
                          color: selected ? Colors.white : idle,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      // Six tabs: a long label (e.g. Categories) shrinks to fit.
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: HomeDesign.navLabel.copyWith(
                          fontSize: 10.5,
                          color: selected ? active : idle,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                        child: Text(spec.label, maxLines: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The raised round cart button in the middle of the dock (not used while
/// Cart is out of the menu; kept to bring it back).
// ignore: unused_element
class _CartButton extends StatelessWidget {
  final _NavSpec spec;
  final bool selected;
  final int count;
  final double barHeight;
  final bool isDark;
  final VoidCallback onTap;

  const _CartButton({
    required this.spec,
    required this.selected,
    required this.count,
    required this.barHeight,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final idle = isDark ? Colors.grey[400]! : HomeDesign.inkMuted;
    final active = isDark ? const Color(0xFF7ED69A) : HomeDesign.brandGreen;
    final surface = isDark ? Theme.of(context).colorScheme.surface : Colors.white;

    return Semantics(
      button: true,
      selected: selected,
      label: count > 0 ? '${spec.label}, $count' : spec.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              scale: selected ? 1.06 : 1,
              child: Container(
                width: 54,
                height: 54,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: surface, shape: BoxShape.circle),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [HomeDesign.ctaLight, HomeDesign.brandGreen],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: HomeDesign.brandGreen.withValues(alpha: selected ? 0.50 : 0.32),
                        blurRadius: selected ? 16 : 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Badge(
                    isLabelVisible: count > 0,
                    offset: const Offset(6, -6),
                    backgroundColor: HomeDesign.orange,
                    label: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    child: Center(
                      child: Icon(
                        selected ? spec.activeIcon : spec.icon,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              spec.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeDesign.navLabel.copyWith(
                fontSize: 11,
                color: selected ? active : idle,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }
}
