import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Shows a creative "Login to access" placeholder for guest users.
///
/// Uses [context.push] so that the login page is pushed on top of the current
/// shell tab, and the user can navigate back with the cancel button on the
/// login page.
///
/// After login the user is returned to [redirectToRoute] (defaults to home).
///
/// Usage: wrap protected tab content with a BlocBuilder on AuthBloc and show
/// this widget when the user is unauthenticated.
class GuestAuthWall extends StatelessWidget {
  /// The route the user should land on after logging in.
  final String redirectToRoute;

  /// Descriptive label shown in text, e.g. "your orders".
  final String contentLabel;

  /// Primary icon to display — should reflect the restricted section.
  final IconData icon;

  const GuestAuthWall({
    super.key,
    required this.redirectToRoute,
    this.contentLabel = 'this page',
    this.icon = Icons.lock_outline_rounded,
  });

  void _goToLogin(BuildContext context) {
    final encoded = Uri.encodeComponent(redirectToRoute);
    // Use push so the login page sits on top of the shell and the user can
    // press the cancel button to pop back to the current tab.
    context.push('${AppRoutes.login}?redirectAfter=$encoded');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final isDark = theme.brightness == Brightness.dark;

    final pageBackground =
        isDark ? theme.scaffoldBackgroundColor : const Color(0xFFF4F7F4);
    final cardColor = isDark ? theme.cardColor : Colors.white;
    final titleColor = isDark ? theme.textTheme.titleLarge?.color : HomeDesign.ink;
    final bodyColor = isDark ? AppColors.grey400 : HomeDesign.inkSoft;
    final mutedColor = isDark ? AppColors.grey400 : HomeDesign.inkMuted;

    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, pageBackground),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SizedBox(height: size.height * 0.1),

              // ── Sign-in card ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusCard),
                  border: isDark ? null : Border.all(color: HomeDesign.line),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Soft green circle icon
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? HomeDesign.brandGreen.withOpacity(0.18)
                            : HomeDesign.brandGreenSoft,
                      ),
                      child: Icon(
                        icon,
                        size: 40,
                        color: HomeDesign.brandGreen,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Title ──
                    Text(
                      l10n.guestWallTitle(contentLabel),
                      style: HomeDesign.headerStrong.copyWith(
                        fontSize: 20,
                        color: titleColor,
                        letterSpacing: -0.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),

                    // ── Subtitle ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        l10n.guestWallSubtitle(contentLabel),
                        style: HomeDesign.body.copyWith(
                          color: bodyColor,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Login Button ──
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _goToLogin(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HomeDesign.brandGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.login_rounded, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n.guestWallLoginButton,
                              style: HomeDesign.headerStrong.copyWith(
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ── Continue browsing hint ──
                    TextButton.icon(
                      onPressed: () => context.go(AppRoutes.home),
                      icon: Icon(
                        Icons.explore_rounded,
                        size: 18,
                        color: mutedColor,
                      ),
                      label: Text(
                        l10n.guestWallContinueBrowsing,
                        style: HomeDesign.caption.copyWith(
                          fontSize: 13,
                          color: mutedColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: size.height * 0.05),
            ],
          ),
        ),
      ),
    );
  }
}
