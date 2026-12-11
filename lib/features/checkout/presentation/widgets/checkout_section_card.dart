import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';

/// Light page background behind the checkout cards.
const Color kCheckoutPageBg = Color(0xFFF4F7F4);

/// Soft shadow shared by the checkout cards.
const List<BoxShadow> kCheckoutCardShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
];

/// Pale circle behind a section icon: brandGreenSoft for the brand green, else a soft tint.
Color _iconCircleColor(Color iconColor) => iconColor == HomeDesign.brandGreen
    ? HomeDesign.brandGreenSoft
    : iconColor.withOpacity(0.12);

/// Decoration of a selectable option tile (delivery option, payment method):
/// green border on a pale green fill when selected, white with a line border otherwise.
BoxDecoration checkoutOptionDecoration({required bool selected}) => BoxDecoration(
  color: selected ? HomeDesign.brandGreenSoft : Colors.white,
  borderRadius: HomeDesign.tileRadius,
  border: Border.all(
    color: selected ? HomeDesign.brandGreen : HomeDesign.line,
    width: selected ? 1.6 : 1,
  ),
);

/// White rounded shadow card with a green icon circle + bold title header, used
/// for checkout sections. Pass [expanded] + [onToggle] to make the body collapsible.
class CheckoutSectionCard extends StatelessWidget {
  final IconData icon;
  final Color? _iconColor;

  /// Header icon colour; the theme's brand colour unless one is given.
  Color get iconColor => _iconColor ?? HomeDesign.brandGreen;
  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool? expanded;
  final VoidCallback? onToggle;
  final EdgeInsetsGeometry bodyPadding;

  const CheckoutSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    Color? iconColor,
    this.actionLabel,
    this.onAction,
    this.expanded,
    this.onToggle,
    this.bodyPadding = const EdgeInsets.fromLTRB(14, 0, 14, 14),
  }) : _iconColor = iconColor;

  @override
  Widget build(BuildContext context) {
    final isOpen = expanded ?? true;

    return Container(
      decoration: checkoutCardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _iconCircleColor(iconColor),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: iconColor, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: HomeDesign.headerStrong.copyWith(fontSize: 15.5),
                    ),
                  ),
                  if (actionLabel != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onAction,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          actionLabel!,
                          style: HomeDesign.viewAll.copyWith(fontSize: 13.5),
                        ),
                      ),
                    ),
                  if (onToggle != null)
                    Icon(
                      isOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: HomeDesign.inkMuted,
                      size: 24,
                    ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: isOpen
                ? Padding(
                    padding: bodyPadding,
                    child: SizedBox(width: double.infinity, child: child),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Section header used at the top of the checkout cards: a green icon in a soft
/// green circle, a bold title and an optional trailing action.
class CheckoutSectionTitle extends StatelessWidget {
  final IconData icon;
  final Color? _iconColor;

  /// Icon colour; the theme's brand colour unless one is given.
  Color get iconColor => _iconColor ?? HomeDesign.brandGreen;
  final String title;
  final Widget? trailing;

  const CheckoutSectionTitle({
    super.key,
    required this.icon,
    required this.title,
    Color? iconColor,
    this.trailing,
  }) : _iconColor = iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _iconCircleColor(iconColor),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: HomeDesign.headerStrong.copyWith(fontSize: 15.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// White rounded shadow card used for every checkout section.
BoxDecoration checkoutCardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: HomeDesign.cardRadius,
  border: Border.all(color: HomeDesign.line),
  boxShadow: kCheckoutCardShadow,
);
