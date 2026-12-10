import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';

/// The app's screen-change animations, shared by the router's pages and by
/// plain `Navigator.push` routes (through [SmoothPageTransitionsBuilder]).
///
/// Every animated page carries the app backdrop ([AppBackground]): scaffolds
/// are transparent, so without it the previous screen would show through
/// while the new one moves in.
class AppTransitions {
  AppTransitions._();

  static const Duration duration = Duration(milliseconds: 340);

  /// Opening a new screen: it slides in a short way from the right while it
  /// fades in; the screen below drifts a little to the left. Back reverses it.
  static Widget slide(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final below = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween<Offset>(begin: Offset.zero, end: const Offset(-0.08, 0)).animate(below),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.28, 0), end: Offset.zero).animate(enter),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0, 0.7, curve: Curves.easeOut),
          ),
          child: AppBackground(child: child),
        ),
      ),
    );
  }

  /// Switching tabs or top-level screens: a soft fade with a slight zoom in.
  static Widget fadeScale(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
        child: AppBackground(child: child),
      ),
    );
  }
}

/// [AppTransitions.slide] for routes pushed with `Navigator.push` /
/// `MaterialPageRoute` (set in the app theme's page transitions).
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AppTransitions.slide(context, animation, secondaryAnimation, child);
  }
}
