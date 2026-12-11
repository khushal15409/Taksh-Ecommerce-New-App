import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/coupons/data/my_coupons_api.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/my_coupons_page.dart';
import 'package:taksh_e_commerce/features/referral/presentation/refer_earn_page.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Profile: My Wallet, My Coupons and Refer & Earn side by side in one row.
/// The coupons tile shows how many coupons are ready to use when that number
/// loads; otherwise it shows a plain line.
class ProfileQuickTiles extends StatefulWidget {
  /// Opens the wallet (the page needs its cubit, so the profile page builds it).
  final VoidCallback onWalletTap;

  const ProfileQuickTiles({super.key, required this.onWalletTap});

  @override
  State<ProfileQuickTiles> createState() => _ProfileQuickTilesState();
}

class _ProfileQuickTilesState extends State<ProfileQuickTiles> {
  int? _activeCoupons;

  @override
  void initState() {
    super.initState();
    _loadCouponCount();
  }

  Future<void> _loadCouponCount() async {
    try {
      final r = await MyCouponsApi().fetch();
      if (mounted) setState(() => _activeCoupons = r.activeCount);
    } catch (_) {
      // No number on the tile; the coupons page shows the error and Retry.
    }
  }

  Future<void> _openCoupons() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MyCouponsPage()),
    );
    // A coupon may have been used meanwhile.
    if (mounted) _loadCouponCount();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final green = HomeDesign.brandGreen;
    final active = _activeCoupons;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _QuickTile(
              icon: Icons.account_balance_wallet_rounded,
              title: l10n.myWalletBannerTitle,
              subtitle: l10n.profileTileWalletSub,
              colors: [green, Color.lerp(green, Colors.black, 0.28)!],
              onTap: widget.onWalletTap,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickTile(
              icon: Icons.confirmation_number_rounded,
              title: l10n.myCouponsTitle,
              subtitle: active != null && active > 0
                  ? l10n.profileTileCouponsReady('$active')
                  : l10n.profileTileCouponsSub,
              colors: const [Color(0xFFFF9A3C), Color(0xFFE8650A)],
              badge: active != null && active > 0 ? '$active' : null,
              onTap: _openCoupons,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickTile(
              icon: Icons.group_add_rounded,
              title: l10n.referEarnTitle,
              subtitle: l10n.profileTileReferSub,
              colors: const [Color(0xFF7B5CFF), Color(0xFF5B3FD6)],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReferEarnPage()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final String? badge;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.last.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Soft circle in the corner for depth.
                Positioned(
                  right: -14,
                  top: -14,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: Colors.white, size: 20),
                          ),
                          const Spacer(),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                              ),
                              child: Text(
                                badge!,
                                style: TextStyle(
                                  color: colors.last,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
