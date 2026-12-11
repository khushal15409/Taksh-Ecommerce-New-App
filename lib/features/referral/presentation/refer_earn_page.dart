import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/my_coupons_page.dart';
import 'package:taksh_e_commerce/features/referral/data/referral_api.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Profile > Refer & Earn: the customer's code to share, what they get, how it
/// works, the friends they invited, and (for a new account) a box to enter a
/// friend's code.
class ReferEarnPage extends StatefulWidget {
  const ReferEarnPage({super.key});

  @override
  State<ReferEarnPage> createState() => _ReferEarnPageState();
}

class _ReferEarnPageState extends State<ReferEarnPage> {
  final _api = ReferralApi();
  late Future<ReferralInfo> _future = _api.fetch();

  static const Color _pageBg = Color(0xFFF6F4FB);
  static const Color _violet = Color(0xFF5B3FD6);
  static const Color _violetDark = Color(0xFF3A23A8);

  Future<void> _reload() async {
    final next = _api.fetch();
    setState(() => _future = next);
    try {
      await next;
    } catch (_) {}
  }

  void _copy(String code) {
    Clipboard.setData(ClipboardData(text: code));
    HapticFeedback.lightImpact();
    AppToast.success(context, AppLocalizations.of(context)!.referCodeCopied);
  }

  Future<void> _share(ReferralInfo info) async {
    try {
      await Share.share(info.shareText.isNotEmpty ? info.shareText : info.code);
    } catch (_) {
      _copy(info.code);
    }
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
        title: Text(l10n.referEarnTitle, style: HomeDesign.headerStrong.copyWith(fontSize: 17)),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
        ),
      ),
      body: RefreshIndicator(
        color: _violet,
        onRefresh: _reload,
        child: FutureBuilder<ReferralInfo>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: _violet));
            }
            if (snap.hasError || !snap.hasData) {
              return _Fill(
                child: _Note(icon: Icons.cloud_off_rounded, text: l10n.referLoadError, action: l10n.retry, onAction: _reload),
              );
            }
            final info = snap.data!;
            if (!info.enabled) {
              return _Fill(child: _Note(icon: Icons.card_giftcard_rounded, text: l10n.referNotActive));
            }
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _Hero(info: info),
                const SizedBox(height: 14),
                _CodeCard(info: info, onCopy: () => _copy(info.code), onShare: () => _share(info)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _Stat(value: info.invited, label: l10n.referStatInvited, color: _violet)),
                    const SizedBox(width: 10),
                    Expanded(child: _Stat(value: info.rewarded, label: l10n.referStatRewarded, color: const Color(0xFF1FA971))),
                    const SizedBox(width: 10),
                    Expanded(child: _Stat(value: info.inReview, label: l10n.referStatReview, color: const Color(0xFFE08600))),
                  ],
                ),
                if (info.rewardKind == 'coupon' && info.rewarded > 0) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MyCouponsPage()),
                      ),
                      icon: const Icon(Icons.confirmation_number_outlined, size: 18, color: _violet),
                      label: Text(l10n.referViewCoupons, style: const TextStyle(color: _violet, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _HowItWorks(info: info),
                if (info.canApplyCode) ...[
                  const SizedBox(height: 16),
                  _ApplyCodeCard(api: _api, onApplied: _reload),
                ],
                const SizedBox(height: 20),
                Text(l10n.referMyReferrals,
                    style: const TextStyle(color: HomeDesign.ink, fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                if (info.referrals.isEmpty)
                  _Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                      child: Column(
                        children: [
                          Icon(Icons.group_add_rounded, size: 36, color: _violet.withValues(alpha: 0.5)),
                          const SizedBox(height: 8),
                          Text(
                            l10n.referNoReferrals,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: HomeDesign.inkMuted, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  _Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < info.referrals.length; i++) ...[
                          if (i > 0) const Divider(height: 1, color: HomeDesign.line),
                          _ReferralTile(entry: info.referrals[i]),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.verified_user_outlined, size: 16, color: HomeDesign.inkMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.referFairUse,
                        style: const TextStyle(color: HomeDesign.inkMuted, fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Fills the scroll view so pull-to-refresh still works on a message.
class _Fill extends StatelessWidget {
  final Widget child;

  const _Fill({required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
    );
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  const _Note({required this.icon, required this.text, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: _ReferEarnPageState._violet.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, size: 40, color: _ReferEarnPageState._violet),
          ),
          const SizedBox(height: 14),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: HomeDesign.ink, fontSize: 15, fontWeight: FontWeight.w800)),
          if (action != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(backgroundColor: _ReferEarnPageState._violet),
              child: Text(action!),
            ),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECE8F7)),
        boxShadow: [
          BoxShadow(color: _ReferEarnPageState._violet.withValues(alpha: 0.06), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

/// Violet banner: the reward headline, with floating gift / coin shapes.
class _Hero extends StatelessWidget {
  final ReferralInfo info;

  const _Hero({required this.info});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = info.rewardText != null ? l10n.referHeroTitle(info.rewardText!) : l10n.referHeroGeneric;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7B5CFF), _ReferEarnPageState._violet, _ReferEarnPageState._violetDark],
        ),
        boxShadow: [
          BoxShadow(color: _ReferEarnPageState._violet.withValues(alpha: 0.32), blurRadius: 22, offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -30, top: -30, child: _Bubble(size: 120, alpha: 0.10)),
          Positioned(right: 60, bottom: -40, child: _Bubble(size: 90, alpha: 0.08)),
          Positioned(left: -20, bottom: -26, child: _Bubble(size: 70, alpha: 0.07)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 14, 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.2),
                      ),
                      if (info.friendRewardText != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                          ),
                          child: Text(
                            l10n.referFriendGets(info.friendRewardText!),
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 86,
                  height: 86,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      const Icon(Icons.card_giftcard_rounded, size: 44, color: Colors.white),
                      Positioned(
                        right: 2,
                        top: 4,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(color: Color(0xFFFFC23D), shape: BoxShape.circle),
                          child: Icon(
                            info.rewardKind == 'points' ? Icons.currency_rupee_rounded : Icons.percent_rounded,
                            size: 15,
                            color: const Color(0xFF7A4A00),
                          ),
                        ),
                      ),
                    ],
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

class _Bubble extends StatelessWidget {
  final double size;
  final double alpha;

  const _Bubble({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );
}

/// The code in a dashed box (tap to copy) and the Share button.
class _CodeCard extends StatelessWidget {
  final ReferralInfo info;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  const _CodeCard({required this.info, required this.onCopy, required this.onShare});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const violet = _ReferEarnPageState._violet;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(l10n.referYourCode,
                style: const TextStyle(color: HomeDesign.inkMuted, fontSize: 12.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            InkWell(
              onTap: onCopy,
              borderRadius: BorderRadius.circular(14),
              child: CustomPaint(
                painter: _DashedBorder(color: violet.withValues(alpha: 0.6)),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: violet.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            info.code,
                            maxLines: 1,
                            style: const TextStyle(
                              color: violet,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.copy_rounded, color: violet, size: 20),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: onShare,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1FA971),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.share_rounded, size: 20),
                label: Text(l10n.referShare, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final Color color;

  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text('$value', style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: HomeDesign.inkMuted, fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  final ReferralInfo info;

  const _HowItWorks({required this.info});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = <(IconData, String)>[
      (Icons.share_rounded, l10n.referStep1),
      (Icons.phone_android_rounded, l10n.referStep2),
      (Icons.redeem_rounded, info.rewardText != null ? l10n.referStep3(info.rewardText!) : l10n.referStep3Generic),
    ];
    return _Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.referHowTitle,
                style: const TextStyle(color: HomeDesign.ink, fontSize: 15.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            for (var i = 0; i < steps.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _ReferEarnPageState._violet.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(steps[i].$1, size: 18, color: _ReferEarnPageState._violet),
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: _ReferEarnPageState._violet.withValues(alpha: 0.15),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 14),
                        child: Text(
                          steps[i].$2,
                          style: const TextStyle(color: HomeDesign.inkSoft, fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.3),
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

/// A new customer who skipped the code at login can still enter it.
class _ApplyCodeCard extends StatefulWidget {
  final ReferralApi api;
  final Future<void> Function() onApplied;

  const _ApplyCodeCard({required this.api, required this.onApplied});

  @override
  State<_ApplyCodeCard> createState() => _ApplyCodeCardState();
}

class _ApplyCodeCardState extends State<_ApplyCodeCard> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _controller.text.trim();
    if (code.length < 4 || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final r = await widget.api.apply(code);
    if (!mounted) return;
    setState(() => _busy = false);
    final msg = r.message ?? AppLocalizations.of(context)!.referLoadError;
    if (r.ok) {
      AppToast.success(context, msg);
      await widget.onApplied();
    } else {
      AppToast.warning(context, msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.card_giftcard_rounded, color: Color(0xFFE08600), size: 20),
                const SizedBox(width: 8),
                Text(l10n.referHaveCode,
                    style: const TextStyle(color: HomeDesign.ink, fontSize: 15, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.referApplyHint,
                style: const TextStyle(color: HomeDesign.inkMuted, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !_busy,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]'))],
                    style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
                    onSubmitted: (_) => _apply(),
                    decoration: InputDecoration(
                      hintText: l10n.referEnterCode,
                      counterText: '',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _busy ? null : _apply,
                    style: FilledButton.styleFrom(
                      backgroundColor: _ReferEarnPageState._violet,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _busy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(l10n.referApply, style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferralTile extends StatelessWidget {
  final ReferralEntry entry;

  const _ReferralTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (Color color, String label, IconData icon) = switch (entry.status) {
      'rewarded' => (const Color(0xFF1FA971), l10n.referStatusRewarded, Icons.check_circle_rounded),
      'rejected' => (const Color(0xFFD64545), l10n.referStatusRejected, Icons.cancel_rounded),
      _ => (const Color(0xFFE08600), l10n.referStatusReview, Icons.schedule_rounded),
    };
    final initial = entry.name.isNotEmpty ? entry.name.characters.first.toUpperCase() : '?';
    final sub = [
      if (entry.mobile != null) entry.mobile!,
      if (entry.date != null) DateFormat('d MMM yyyy').format(entry.date!),
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: _ReferEarnPageState._violet.withValues(alpha: 0.12),
            child: Text(initial,
                style: const TextStyle(color: _ReferEarnPageState._violet, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: HomeDesign.ink, fontWeight: FontWeight.w800)),
                if (sub.isNotEmpty)
                  Text(sub, style: const TextStyle(color: HomeDesign.inkMuted, fontSize: 11.5, fontWeight: FontWeight.w600)),
                if (entry.rewardText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('🎁 ${entry.rewardText}',
                        style: const TextStyle(color: Color(0xFF1FA971), fontSize: 11.5, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13, color: color),
                const SizedBox(width: 3),
                Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  final Color color;

  const _DashedBorder({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)));
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder old) => old.color != color;
}
