import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/auth/domain/entities/user.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// A small tip above the bottom menu, with an arrow pointing at the Profile
/// tab: "Complete your profile". Shown at most once a day per account, only
/// to a logged-in customer whose name, email or birthday is still empty.
///
/// Put it in a [Stack] over the shell body; it fills the stack and lays out
/// its own card at the bottom right.
class ProfileCompletionNudge extends StatefulWidget {
  /// Which tab is open: no tip while the Profile tab itself is open.
  final bool onProfileTab;

  /// Number of tabs in the bottom menu and the Profile tab's position, to aim the arrow.
  final int tabCount;
  final int profileTabIndex;

  /// Opens the Profile tab.
  final VoidCallback onOpen;

  const ProfileCompletionNudge({
    super.key,
    required this.onProfileTab,
    required this.tabCount,
    required this.profileTabIndex,
    required this.onOpen,
  });

  /// True when something the customer can fill in on the profile is empty.
  static bool isIncomplete(User user) {
    bool empty(String? v) => v == null || v.trim().isEmpty;
    return empty(user.name) || empty(user.email) || empty(user.birthday);
  }

  @override
  State<ProfileCompletionNudge> createState() => _ProfileCompletionNudgeState();
}

class _ProfileCompletionNudgeState extends State<ProfileCompletionNudge>
    with SingleTickerProviderStateMixin {
  static const String _prefsKey = 'profile_nudge_shown';

  /// Must match the bottom menu's outer padding (CustomBottomNavBar).
  static const double _navSidePadding = 12;

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  Timer? _poll;
  Timer? _hide;
  int _tries = 0;
  bool _visible = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // Let the start-up popups (offers, referral result, rating) go first.
    _poll = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  @override
  void didUpdateWidget(covariant ProfileCompletionNudge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onProfileTab && _visible) _dismiss();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _hide?.cancel();
    _anim.dispose();
    super.dispose();
  }

  String _today() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  Future<void> _check() async {
    if (_done || !mounted) return;
    // Give up quietly after about a minute of waiting (e.g. a dialog stayed open).
    if (++_tries > 20) {
      _stopPolling();
      return;
    }

    final auth = context.read<AuthBloc>().state;
    if (auth is! Authenticated) return; // Guest or still loading: try again later.
    if (!ProfileCompletionNudge.isIncomplete(auth.user)) {
      _stopPolling();
      return;
    }
    if (widget.onProfileTab) return;
    // A dialog or a full screen page is on top of the menu.
    if (ModalRoute.of(context)?.isCurrent == false) return;

    final mark = '${auth.user.id}:${_today()}';
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_prefsKey) == mark) {
        _stopPolling();
        return;
      }
      if (!mounted || _done) return;
      await prefs.setString(_prefsKey, mark);
    } catch (_) {
      _stopPolling(); // No storage: skip the tip rather than show it every time.
      return;
    }
    if (!mounted) return;

    _stopPolling();
    setState(() => _visible = true);
    _anim.forward(from: 0);
    _hide = Timer(const Duration(seconds: 8), _dismiss);
  }

  void _stopPolling() {
    _done = true;
    _poll?.cancel();
  }

  Future<void> _dismiss() async {
    _hide?.cancel();
    if (!mounted || !_visible) return;
    await _anim.reverse();
    if (mounted) setState(() => _visible = false);
  }

  void _open() {
    _dismiss();
    widget.onOpen();
  }

  @override
  Widget build(BuildContext context) {
    // Always a Positioned child, so it never takes part in the Stack's size.
    if (!_visible) {
      return const Positioned(right: 0, bottom: 0, width: 0, height: 0, child: SizedBox());
    }

    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final slot = (width - _navSidePadding * 2) / widget.tabCount;
    // Distance from the right screen edge to the middle of the Profile tab.
    final tabCenterFromRight =
        _navSidePadding + slot * (widget.tabCount - 1 - widget.profileTabIndex) + slot / 2;
    final cardWidth = (width - 24).clamp(200.0, 320.0);
    const arrowWidth = 18.0;
    // Arrow position inside the card (card is pinned to the right edge).
    final arrowRight = (tabCenterFromRight - 12 - arrowWidth / 2)
        .clamp(14.0, cardWidth - arrowWidth - 14);

    final green = HomeDesign.brandGreen;
    final curve = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);

    return Positioned(
      right: 12,
      bottom: 2,
      width: cardWidth,
      child: FadeTransition(
        opacity: _anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1).animate(curve),
          alignment: Alignment.bottomRight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _open,
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [green, Color.lerp(green, Colors.black, 0.25)!],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: green.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_add_alt_1_rounded,
                                color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.profileNudgeTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.profileNudgeBody,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: _dismiss,
                            tooltip: l10n.offerClose,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: arrowRight),
                child: CustomPaint(
                  size: const Size(arrowWidth, 9),
                  painter: _ArrowPainter(Color.lerp(green, Colors.black, 0.2)!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small triangle pointing down.
class _ArrowPainter extends CustomPainter {
  final Color color;
  const _ArrowPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) => oldDelegate.color != color;
}
