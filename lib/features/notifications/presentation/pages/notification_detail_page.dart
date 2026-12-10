import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/notifications/domain/entities/app_notification.dart';
import 'package:taksh_e_commerce/features/notifications/presentation/widgets/notification_visuals.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Notification detail screen: the title, time and full message of the notification the
/// customer opened (sent from the admin panel).
class NotificationDetailPage extends StatelessWidget {
  final AppNotification? notification;

  const NotificationDetailPage({super.key, this.notification});

  void _shopNow(BuildContext context) => context.go(AppRoutes.home);

  void _viewOrders(BuildContext context) => context.go(AppRoutes.orders);

  /// Offers lead to shopping, order / delivery / payment / review notifications to the
  /// customer's orders; a general notification has no action.
  static bool _isOffer(AppNotification n) => n.isOffer;

  static bool _hasOrdersAction(AppNotification n) =>
      n.isOrder ||
      n.type == NotificationType.payment ||
      n.type == NotificationType.review;


  static const Color _pageBackground = Color(0xFFF4F7F4);

  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// [fallback] keeps the default implied back button (used when the page was
  /// opened without a notification and may have nothing to pop).
  PreferredSizeWidget _appBar(BuildContext context, {bool fallback = false}) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 60,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      automaticallyImplyLeading: fallback,
      foregroundColor: HomeDesign.ink,
      centerTitle: true,
      shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
      leading: fallback
          ? null
          : IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 24),
              color: HomeDesign.ink,
            ),
      title: Text(
        'Notification Details',
        textAlign: TextAlign.center,
        style: HomeDesign.headerStrong.copyWith(fontSize: 17),
      ),
      actions: fallback ? null : const [SizedBox(width: 48)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = notification;
    if (n == null) return _buildUnavailable(context);
    final visual = NotificationVisual.of(n.type);

    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: _appBar(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          14,
          16,
          14,
          MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isOffer(n)) ...[
              _buildHero(context, n),
              const SizedBox(height: 14),
            ],
            _buildBody(context, n, visual),
            if (_isOffer(n)) ...[
              const SizedBox(height: 18),
              _buildActionButton(
                context,
                label: 'Shop Now',
                onTap: () => _shopNow(context),
              ),
            ] else if (_hasOrdersAction(n)) ...[
              const SizedBox(height: 18),
              _buildActionButton(
                context,
                label: AppLocalizations.of(context)!.viewMyOrders,
                onTap: () => _viewOrders(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, AppNotification n) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 170),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3E8), Color(0xFFFFF7F0)],
        ),
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.orange.withOpacity(0.2)),
        boxShadow: _cardShadow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            top: -6,
            child: Icon(
              Icons.local_offer_rounded,
              size: 72,
              color: HomeDesign.orange.withOpacity(0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: HomeDesign.orange.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  size: 19,
                  color: HomeDesign.orangeDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                n.title,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: HomeDesign.headerStrong.copyWith(
                  fontSize: 22,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => _shopNow(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: HomeDesign.orange,
                    borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Shop Now',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded,
                          size: 16, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppNotification n,
    NotificationVisual visual,
  ) {
    final sentAt = n.sentAt;
    final when = sentAt != null
        ? DateFormat('d MMM yyyy, h:mm a').format(sentAt)
        : n.timeAgo;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              color: visual.background.withOpacity(0.45),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(HomeDesign.radiusCard),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: visual.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: visual.color.withOpacity(0.18)),
                  ),
                  child: Icon(visual.icon, color: visual.color, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: HomeDesign.headerStrong.copyWith(
                          fontSize: 17,
                          height: 1.25,
                        ),
                      ),
                      if (when.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: HomeDesign.inkMuted,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(when, style: HomeDesign.caption),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: HomeDesign.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: SelectableText(
              n.message,
              style: HomeDesign.body.copyWith(
                fontSize: 14.5,
                height: 1.5,
                color: HomeDesign.ink.withOpacity(0.82),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Shown when the screen is opened without a notification (for example after the app
  /// was restored): nothing is invented, the customer is sent back to the list.
  Widget _buildUnavailable(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: _appBar(context, fallback: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HomeDesign.brandGreen.withOpacity(0.15),
                  ),
                ),
                child: Icon(
                  Icons.notifications_off_outlined,
                  size: 38,
                  color: HomeDesign.brandGreen,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'This notification is not available.',
                textAlign: TextAlign.center,
                style: HomeDesign.headerStrong.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => context.go(AppRoutes.notifications),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Back to notifications'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: HomeDesign.orange,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: HomeDesign.orange.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
