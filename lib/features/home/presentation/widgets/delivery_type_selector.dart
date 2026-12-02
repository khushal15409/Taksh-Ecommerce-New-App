import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/home_mode_theme.dart';
import 'package:taksh_e_commerce/core/utils/logger/logger.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

enum DeliveryType {
  quick,
  standard,
  services,
}

const _tileImages = <DeliveryType, String>{
  DeliveryType.standard: 'assets/images/shops/menu_standard.png',
  DeliveryType.quick: 'assets/images/shops/menu_quick.png',
  DeliveryType.services: 'assets/images/shops/menu_services.png',
};

/// Delivery type selector with tabs for quick, standard, and services
/// Uses Indian flag tricolor theme
class DeliveryTypeSelector extends StatelessWidget {
  final DeliveryType selectedDeliveryType;
  final ValueChanged<DeliveryType> onDeliveryTypeChanged;

  const DeliveryTypeSelector({
    super.key,
    required this.selectedDeliveryType,
    required this.onDeliveryTypeChanged,
  });

  static final _log =
      loggerWithContext({'feature': 'home', 'widget': 'DeliveryTypeSelector'});

  /// Height of the 2x2 grid (two rows of [rowHeight] plus the gap).
  static const double rowHeight = 54;
  static const double gap = 8;
  static const double totalHeight = rowHeight * 2 + gap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _buildDeliveryTab(
                DeliveryType.quick,
                l10n.quickDelivery.replaceAll(' ', '\n'),
              ),
              const SizedBox(width: gap),
              _buildDeliveryTab(
                DeliveryType.standard,
                l10n.standardDelivery.replaceAll(' ', '\n'),
              ),
            ],
          ),
        ),
        const SizedBox(height: gap),
        Expanded(
          child: Row(
            children: [
              _buildDeliveryTab(DeliveryType.services, l10n.services),
              const SizedBox(width: gap),
              _buildShopsTile(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryTab(DeliveryType type, String label) {
    final isSelected = selectedDeliveryType == type;
    final theme = HomeModeTheme.of(type);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          onDeliveryTypeChanged(type);
          _log.infoWithContext(
            'Delivery type changed',
            {'type': type.name},
          );
        },
        child: _MenuTile(
          label: label,
          icon: theme.tabIcon,
          image: _tileImages[type],
          accent: theme.accent,
          accentDark: theme.accentDark,
          accentSoft: theme.accentSoft,
          isSelected: isSelected,
        ),
      ),
    );
  }

  /// Shops is not a home mode: it opens its own Shops screen.
  Widget _buildShopsTile(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.shops),
        child: const _MenuTile(
          label: 'Shops',
          icon: Icons.storefront_rounded,
          image: 'assets/images/shops/menu_shops.png',
          accent: Color(0xFFE8730C),
          accentDark: Color(0xFFC25A00),
          accentSoft: Color(0xFFFFEBD6),
          isSelected: false,
        ),
      ),
    );
  }
}

/// One rounded menu tile: tinted card, coloured icon box on the left, label on the right.
class _MenuTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final Color accentDark;
  final Color accentSoft;
  final bool isSelected;
  final String? image;

  const _MenuTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.isSelected,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    final parts = label.split('\n');
    final title = parts.first;
    final sub = parts.length > 1 ? parts.sublist(1).join(' ') : null;
    final titleColor = isSelected ? Colors.white : const Color(0xFF1F1F1F);
    final subColor = isSelected
        ? Colors.white.withOpacity(0.85)
        : accentDark.withOpacity(0.85);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isSelected
              ? [accent, accentDark]
              : [Colors.white.withOpacity(0.96), accentSoft],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected
              ? Colors.white.withOpacity(0.6)
              : accent.withOpacity(0.18),
          width: isSelected ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isSelected ? accent : Colors.black)
                .withOpacity(isSelected ? 0.4 : 0.07),
            blurRadius: isSelected ? 12 : 8,
            offset: Offset(0, isSelected ? 5 : 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: (isSelected && image == null)
                  ? Colors.white.withOpacity(0.22)
                  : Colors.white,
              boxShadow: isSelected
                  ? null
                  : [
                      BoxShadow(
                        color: accent.withOpacity(0.18),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: image == null
                ? Icon(icon, size: 20, color: isSelected ? Colors.white : accent)
                : Padding(
                    padding: const EdgeInsets.all(3),
                    child: Image.asset(
                      image!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(icon,
                          size: 20,
                          color: isSelected ? Colors.white : accent),
                    ),
                  ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    height: 1.15,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: subColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      height: 1.15,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
