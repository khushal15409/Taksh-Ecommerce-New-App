import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/app_palette.dart';

/// The app-wide page backdrop: one soft, slightly darker light-green/blue image behind
/// every screen. Purely decorative and static (no animation); ignores pointers and never
/// affects layout. Scaffolds are transparent so this shows through on every page.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  static const String asset = 'assets/images/backgrounds/home_standard_bg.jpg';

  /// Solid colour shown for the first frame and if the image cannot load.
  static const Color fallback = Color(0xFFF3F9F5);

  /// Background colour for a page's Scaffold: transparent in the light theme, so
  /// the theme's light-to-white backdrop shows on every screen; [dark] (the page's
  /// own colour) in the dark theme, exactly as before.
  static Color? scaffold(BuildContext context, [Color? dark]) =>
      Theme.of(context).brightness == Brightness.dark ? dark : Colors.transparent;

  @override
  Widget build(BuildContext context) {
    // Always the same shape (backdrop, then the page at index 1), so switching the
    // theme or dark mode only repaints the backdrop and never rebuilds the page
    // (navigation, scroll and forms keep their state).
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: _backdrop(context)),
        child,
      ],
    );
  }

  Widget _backdrop(BuildContext context) {
    // Dark theme keeps its solid dark surface (the image is a light-theme design).
    if (Theme.of(context).brightness == Brightness.dark) {
      return ColoredBox(color: Theme.of(context).colorScheme.surface);
    }
    final palette = AppThemeController.palette;
    if (!palette.useBackgroundImage) {
      // Light wash in the theme's colour fading to white, with two soft glows.
      return Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.primarySoft, palette.pageWash.first, palette.pageWash.last, Colors.white],
                stops: const [0.0, 0.28, 0.7, 1.0],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(1.1, -0.95),
                radius: 0.9,
                colors: [palette.primary.withValues(alpha: 0.10), palette.primary.withValues(alpha: 0.0)],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-1.2, 0.85),
                radius: 0.85,
                colors: [palette.accent.withValues(alpha: 0.07), palette.accent.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ],
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: fallback),
        Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Page transition that keeps the background image on every route, so a transparent
/// Scaffold never shows the previous page through it while a route slides in.
class BackgroundPageTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;

  const BackgroundPageTransitionsBuilder(this.inner);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      AppBackground(child: child),
    );
  }
}
