import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Grey placeholder that pulses while content loads.
class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({super.key, this.width, required this.height, this.radius = 12});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: const Color(0xFFEDF1EE),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Shape of the home while it loads: category strip, banner, a product row.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(double w, double h, int n) => SizedBox(
          height: h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
            itemCount: n,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, __) => SkeletonBox(width: w, height: h),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(68, 86, 6),
        const SizedBox(height: 18),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
          child: SkeletonBox(height: 150, radius: 18),
        ),
        const SizedBox(height: 22),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: HomeDesign.pagePadding),
          child: SkeletonBox(width: 170, height: 20, radius: 6),
        ),
        const SizedBox(height: 12),
        row(156, 240, 3),
      ],
    );
  }
}

/// Icon, title, text and an optional button, centred.
class HomeMessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  const HomeMessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(color: HomeDesign.brandGreenSoft, shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: HomeDesign.brandGreen),
          ),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: HomeDesign.sectionTitle),
          const SizedBox(height: 6),
          Text(body, textAlign: TextAlign.center, style: HomeDesign.body),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: HomeDesign.brandGreen,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HomeDesign.radiusPill)),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class HomeErrorView extends StatelessWidget {
  final bool offline;
  final String message;
  final VoidCallback onRetry;

  const HomeErrorView({super.key, required this.offline, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HomeMessageView(
      icon: offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
      title: l10n.homeErrorTitle,
      body: offline ? l10n.homeOfflineBody : message,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// Card asking for a delivery location (shown while none is known). Products
/// are still listed: the Standard ones that deliver anywhere.
class LocationPromptCard extends StatelessWidget {
  final VoidCallback onSetLocation;

  const LocationPromptCard({super.key, required this.onSetLocation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 0, HomeDesign.pagePadding, 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E8),
          borderRadius: HomeDesign.cardRadius,
          border: Border.all(color: const Color(0xFFFFDDB8)),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on_rounded, color: HomeDesign.orange, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.homeSetLocationTitle, style: HomeDesign.productName.copyWith(fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(l10n.homeSetLocationBody, style: HomeDesign.caption),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onSetLocation,
              style: TextButton.styleFrom(
                backgroundColor: HomeDesign.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HomeDesign.radiusPill)),
              ),
              child: Text(l10n.homeSetLocationAction, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line saying whether Quick delivery reaches the customer's location.
class QuickAvailabilityNotice extends StatelessWidget {
  final bool available;

  const QuickAvailabilityNotice({super.key, required this.available});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 0, HomeDesign.pagePadding, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: available ? HomeDesign.quickTagBg : HomeDesign.standardTagBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              available ? Icons.bolt_rounded : Icons.local_shipping_outlined,
              size: 18,
              color: available ? HomeDesign.quickTagInk : HomeDesign.standardTagInk,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                available ? l10n.homeQuickAvailable : l10n.homeQuickUnavailable,
                style: HomeDesign.caption.copyWith(
                  color: available ? HomeDesign.quickTagInk : HomeDesign.standardTagInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
