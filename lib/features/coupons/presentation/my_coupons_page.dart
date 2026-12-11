import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/features/coupons/data/my_coupons_api.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/widgets/coupon_ticket.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Profile > My Coupons: every coupon the customer has, active ones on top,
/// then coming soon, then used & expired (faded, stamped).
class MyCouponsPage extends StatefulWidget {
  final MyCouponsApi? api;

  const MyCouponsPage({super.key, this.api});

  @override
  State<MyCouponsPage> createState() => _MyCouponsPageState();
}

class _MyCouponsPageState extends State<MyCouponsPage> {
  late final MyCouponsApi _api = widget.api ?? MyCouponsApi();
  late Future<MyCouponsResult> _future = _api.fetch();

  static const Color _pageBg = Color(0xFFF4F7F4);

  Future<void> _reload() async {
    final next = _api.fetch();
    setState(() => _future = next);
    try {
      await next;
    } catch (_) {
      // Shown by the FutureBuilder.
    }
  }

  void _copy(MyCoupon coupon) {
    final l10n = AppLocalizations.of(context)!;
    Clipboard.setData(ClipboardData(text: coupon.code));
    HapticFeedback.lightImpact();
    AppToast.success(context, l10n.couponCopied, message: l10n.couponCopiedHint);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: HomeDesign.ink),
        title: Text(
          l10n.myCouponsTitle,
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
        ),
      ),
      body: RefreshIndicator(
        color: HomeDesign.brandGreen,
        onRefresh: _reload,
        child: FutureBuilder<MyCouponsResult>(
          future: _future,
          builder: (context, snap) {
            final slivers = <Widget>[];
            if (snap.connectionState != ConnectionState.done) {
              slivers
                ..add(const SliverToBoxAdapter(child: _HeroSkeleton()))
                ..add(SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, __) => const _TicketSkeleton(),
                ));
            } else if (snap.hasError || !snap.hasData) {
              slivers.add(SliverFillRemaining(
                hasScrollBody: false,
                child: _Message(
                  icon: Icons.cloud_off_rounded,
                  title: l10n.couponsLoadError,
                  action: l10n.retry,
                  onAction: _reload,
                ),
              ));
            } else {
              final result = snap.data!;
              slivers.add(SliverToBoxAdapter(child: _Hero(activeCount: result.activeCount)));
              if (result.coupons.isEmpty) {
                slivers.add(SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Message(
                    icon: Icons.confirmation_number_outlined,
                    title: l10n.couponsEmptyTitle,
                    body: l10n.couponsEmptyBody,
                  ),
                ));
              } else {
                final active = result.coupons.where((c) => c.isActive).toList();
                final upcoming = result.coupons.where((c) => c.status == CouponStatus.upcoming).toList();
                final past = result.coupons.where((c) => c.isPast).toList();
                void section(String title, List<MyCoupon> list, Color dot) {
                  if (list.isEmpty) return;
                  slivers.add(SliverToBoxAdapter(
                    child: _SectionHeader(title: title, count: list.length, dot: dot),
                  ));
                  slivers.add(SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: CouponTicket(
                        coupon: list[i],
                        onCopy: list[i].isActive ? () => _copy(list[i]) : null,
                      ),
                    ),
                  ));
                }

                section(l10n.couponSectionActive, active, HomeDesign.brandGreen);
                section(l10n.couponSectionUpcoming, upcoming, const Color(0xFF4A5BD8));
                section(l10n.couponSectionPast, past, HomeDesign.inkMuted);
              }
            }
            slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 28)));
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: slivers,
            );
          },
        ),
      ),
    );
  }
}

/// Green banner on top: gift icon and how many coupons are ready to use.
class _Hero extends StatelessWidget {
  final int activeCount;

  const _Hero({required this.activeCount});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HomeDesign.brandGreen, HomeDesign.brandGreenDark],
        ),
        boxShadow: [
          BoxShadow(
            color: HomeDesign.brandGreen.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.myCouponsActiveCount('$activeCount'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.myCouponsSubtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.redeem_rounded, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color dot;

  const _SectionHeader({required this.title, required this.count, required this.dot});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                color: HomeDesign.ink,
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: dot.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            ),
            child: Text(
              '$count',
              style: TextStyle(color: dot, fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onAction;

  const _Message({required this.icon, required this.title, this.body, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreen.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: HomeDesign.brandGreen),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: HomeDesign.ink, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: HomeDesign.inkMuted, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
          if (action != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(backgroundColor: HomeDesign.brandGreen),
              child: Text(action!),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFE6ECE7),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _TicketSkeleton extends StatelessWidget {
  const _TicketSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 124,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 98,
            decoration: const BoxDecoration(
              color: Color(0xFFE6ECE7),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(16)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in const [0.8, 0.55, 0.45])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FractionallySizedBox(
                        widthFactor: w,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDF1EE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
