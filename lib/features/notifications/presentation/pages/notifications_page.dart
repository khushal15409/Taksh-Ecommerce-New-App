import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:taksh_e_commerce/features/notifications/domain/entities/app_notification.dart';
import 'package:taksh_e_commerce/features/notifications/presentation/widgets/notification_visuals.dart';

const Color _pageBackground = Color(0xFFF4F7F4);

/// Notifications list with All / Unread / Offers / Orders tabs, backed by the
/// customer notification API (created from the admin panel).
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

enum _Tab { all, unread, offers, orders }

class _NotificationsPageState extends State<NotificationsPage> {
  _Tab _tab = _Tab.all;
  final NotificationsCubit _cubit = getIt<NotificationsCubit>();
  final ScrollController _scroll = ScrollController();

  bool get _isLoggedIn => context.read<AuthBloc>().state is Authenticated;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    // Guests have no inbox; the page shows a login prompt instead.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isLoggedIn) _cubit.refresh();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.hasClients &&
        _scroll.position.pixels >= _scroll.position.maxScrollExtent - 240) {
      _cubit.loadMore();
    }
  }

  List<AppNotification> _filtered(List<AppNotification> items) {
    switch (_tab) {
      case _Tab.all:
        return items;
      case _Tab.unread:
        return items.where((n) => n.isUnread).toList();
      case _Tab.offers:
        return items.where((n) => n.isOffer).toList();
      case _Tab.orders:
        return items.where((n) => n.isOrder).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      bloc: _cubit,
      builder: (context, state) {
        final list = _filtered(state.items);
        final unread = state.items.where((n) => n.isUnread).length;

        return Scaffold(
          backgroundColor: AppBackground.scaffold(context, _pageBackground),
          appBar: AppBar(
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: 60,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            automaticallyImplyLeading: false,
            centerTitle: true,
            shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 24),
              color: HomeDesign.ink,
            ),
            title: Text(
              'Notifications',
              textAlign: TextAlign.center,
              style: HomeDesign.headerStrong.copyWith(fontSize: 17),
            ),
            actions: [
              // Same width as the back button so the title stays centred.
              SizedBox(
                width: 48,
                child: unread > 0
                    ? IconButton(
                        tooltip: 'Mark all as read',
                        onPressed: _cubit.markAllRead,
                        icon: const Icon(Icons.done_all_rounded, size: 22),
                        color: HomeDesign.brandGreen,
                      )
                    : null,
              ),
            ],
          ),
          body: Column(
            children: [
              _buildTabs(unread),
              Expanded(child: _buildBody(state, list)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(NotificationsState state, List<AppNotification> list) {
    if (!_isLoggedIn) {
      return _message(
        'Please log in to see your notifications',
        action: 'Log in',
        onAction: () => context.push(AppRoutes.login),
      );
    }
    if (state.loading) {
      return Center(
        child: Container(
          width: 72,
          height: 72,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: CircularProgressIndicator(
            strokeWidth: 2.6,
            color: HomeDesign.brandGreen,
          ),
        ),
      );
    }
    if (state.error != null && state.items.isEmpty) {
      return _message(
        state.error!,
        action: 'Retry',
        onAction: _cubit.refresh,
      );
    }

    return RefreshIndicator(
      color: HomeDesign.brandGreen,
      onRefresh: _cubit.refresh,
      child: list.isEmpty
          // Scrollable so pull-to-refresh also works on an empty list.
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 110),
                Center(child: _stateIcon(Icons.notifications_none_rounded)),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'No notifications',
                    style: HomeDesign.headerStrong,
                  ),
                ),
              ],
            )
          : ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                14,
                6,
                14,
                MediaQuery.of(context).padding.bottom + 20,
              ),
              itemCount: list.length + (state.loadingMore ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                if (i >= list.length) {
                  return Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: HomeDesign.brandGreen,
                        ),
                      ),
                    ),
                  );
                }
                final n = list[i];
                return _NotificationCard(
                  notification: n,
                  onTap: () {
                    _cubit.markRead(n);
                    context.push(
                      AppRoutes.notificationDetail,
                      extra: n.copyWith(isUnread: false),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _stateIcon(IconData icon) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: HomeDesign.brandGreenSoft,
        shape: BoxShape.circle,
        border: Border.all(
          color: HomeDesign.brandGreen.withOpacity(0.15),
        ),
      ),
      child: Icon(icon, size: 38, color: HomeDesign.brandGreen),
    );
  }

  Widget _message(String text, {String? action, VoidCallback? onAction}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _stateIcon(Icons.notifications_none_rounded),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: HomeDesign.headerStrong.copyWith(
                fontSize: 15,
                height: 1.35,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 18),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(action),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTabs(int unreadCount) {
    final labels = {
      _Tab.all: 'All',
      _Tab.unread: 'Unread ($unreadCount)',
      _Tab.offers: 'Offers',
      _Tab.orders: 'Orders',
    };
    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        children: [
          for (final t in _Tab.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _tab = t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _tab == t ? HomeDesign.brandGreen : Colors.white,
                    borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                    border: Border.all(
                      color: _tab == t
                          ? HomeDesign.brandGreen
                          : HomeDesign.line,
                    ),
                    boxShadow: _tab == t
                        ? [
                            BoxShadow(
                              color: HomeDesign.brandGreen.withOpacity(0.22),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : HomeDesign.softShadow,
                  ),
                  child: Text(
                    labels[t]!,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _tab == t ? Colors.white : HomeDesign.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final visual = NotificationVisual.of(notification.type);
    final unread = notification.isUnread;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: unread ? const Color(0xFFF3FBF5) : Colors.white,
          borderRadius: HomeDesign.cardRadius,
          border: Border.all(
            color: unread
                ? HomeDesign.brandGreen.withOpacity(0.22)
                : HomeDesign.line,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: HomeDesign.cardRadius,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: visual.background,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: visual.color.withOpacity(0.15),
                        ),
                      ),
                      child: Icon(visual.icon, color: visual.color, size: 23),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: HomeDesign.productName.copyWith(
                                    fontSize: 14.5,
                                    fontWeight: unread
                                        ? FontWeight.w900
                                        : FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (unread) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: notification.dotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notification.message,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: HomeDesign.body.copyWith(fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: HomeDesign.inkMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                notification.timeAgo,
                                style: HomeDesign.caption,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 12, left: 4),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: HomeDesign.inkMuted,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    color: HomeDesign.brandGreen,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
