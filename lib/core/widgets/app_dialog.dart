import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';

/// What a popup is about; picks the colour of its icon badge and its main
/// (filled) button.
enum AppDialogTone { brand, info, success, warning, danger }

extension AppDialogToneColors on AppDialogTone {
  Color get color => switch (this) {
        // Brand, success and info follow the App Theme's main colour and
        // warning its accent, so every popup matches the active theme. Only
        // danger stays red in every theme.
        AppDialogTone.brand => HomeDesign.brandGreen,
        AppDialogTone.success => HomeDesign.brandGreen,
        AppDialogTone.info => HomeDesign.brandGreen,
        AppDialogTone.warning => HomeDesign.orange,
        AppDialogTone.danger => HomeDesign.discountRed,
      };

  Color get colorLight => switch (this) {
        AppDialogTone.brand => HomeDesign.ctaLight,
        AppDialogTone.success => HomeDesign.ctaLight,
        AppDialogTone.info => HomeDesign.ctaLight,
        AppDialogTone.warning => Color.lerp(HomeDesign.orange, Colors.white, 0.3)!,
        AppDialogTone.danger => const Color(0xFFFF6B6B),
      };
}

/// Round icon badge used at the top of every popup: a soft halo with a
/// gradient disc and a white icon.
class AppDialogIconBadge extends StatelessWidget {
  final IconData icon;
  final AppDialogTone tone;
  final double size;

  const AppDialogIconBadge({
    super.key,
    required this.icon,
    this.tone = AppDialogTone.brand,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final c = tone.color;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.11),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.withOpacity(0.10),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tone.colorLight, c],
          ),
          boxShadow: [
            BoxShadow(
              color: c.withOpacity(0.30),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.40),
      ),
    );
  }
}

/// The app's popup: a drop-in replacement for [AlertDialog].
///
/// It takes the same `title` / `content` / `actions` (and accepts, but
/// ignores, AlertDialog's styling arguments so existing calls compile), and
/// draws them in one design: white rounded card, a tinted top wash, an icon
/// badge ([iconData] + [tone], or a custom [icon]), centred title and text,
/// and the actions as full-width pill buttons. The action widgets themselves
/// are untouched, so what they do and what they pop is unchanged.
class AppAlertDialog extends StatelessWidget {
  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;

  /// A custom widget for the top badge (takes precedence over [iconData]).
  final Widget? icon;

  /// Icon drawn in an [AppDialogIconBadge] of [tone].
  final IconData? iconData;
  final AppDialogTone tone;

  /// Centre the content text (off for forms).
  final bool centerContent;

  /// Show a small close (X) button in the corner; it pops with [closeResult].
  final bool showClose;
  final Object? closeResult;

  // AlertDialog arguments kept for source compatibility; the design owns these.
  final Color? backgroundColor;
  final Color? surfaceTintColor;
  final ShapeBorder? shape;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? actionsPadding;
  final MainAxisAlignment? actionsAlignment;
  final VerticalDirection? actionsOverflowDirection;
  final EdgeInsets? insetPadding;
  final bool scrollable;

  const AppAlertDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.icon,
    this.iconData,
    this.tone = AppDialogTone.brand,
    this.centerContent = true,
    this.showClose = false,
    this.closeResult,
    this.backgroundColor,
    this.surfaceTintColor,
    this.shape,
    this.contentPadding,
    this.actionsPadding,
    this.actionsAlignment,
    this.actionsOverflowDirection,
    this.insetPadding,
    this.scrollable = false,
  });

  static const double radius = 26;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = dark ? theme.colorScheme.surface : Colors.white;
    final ink = dark ? theme.colorScheme.onSurface : HomeDesign.ink;
    final inkSoft = dark ? theme.colorScheme.onSurface.withOpacity(0.75) : HomeDesign.inkSoft;
    final c = tone.color;

    final badge = icon ?? (iconData != null ? AppDialogIconBadge(icon: iconData!, tone: tone) : null);
    final buttons = actions ?? const <Widget>[];

    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Soft tone wash across the top.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 110,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [c.withOpacity(dark ? 0.18 : 0.14), c.withOpacity(0)],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(22, badge != null ? 24 : 26, 22, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (badge != null) ...[
                      Center(child: badge),
                      const SizedBox(height: 16),
                    ],
                    if (title != null)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: showClose ? 18 : 0),
                        child: DefaultTextStyle.merge(
                          textAlign: TextAlign.center,
                          style: HomeDesign.headerStrong.copyWith(fontSize: 19, color: ink, height: 1.25),
                          child: Center(child: title!),
                        ),
                      ),
                    if (content != null)
                      Flexible(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(top: title != null ? 10 : 0),
                          child: DefaultTextStyle.merge(
                            textAlign: centerContent ? TextAlign.center : TextAlign.start,
                            style: HomeDesign.body.copyWith(color: inkSoft, fontSize: 14, height: 1.45),
                            child: content!,
                          ),
                        ),
                      ),
                    if (buttons.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      _DialogActions(tone: tone, actions: buttons),
                    ],
                  ],
                ),
              ),
              if (showClose)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: dark ? Colors.white10 : Color.lerp(c, Colors.white, 0.9),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(closeResult),
                      child: SizedBox(
                        width: 34,
                        height: 34,
                        child: Icon(Icons.close_rounded, size: 19, color: inkSoft),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays out the action buttons (side by side for two, stacked for three or
/// more) and gives every button kind the popup's pill style. Styles set on a
/// button itself still win, so a red "Delete" stays red.
class _DialogActions extends StatelessWidget {
  final AppDialogTone tone;
  final List<Widget> actions;

  const _DialogActions({required this.tone, required this.actions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final c = tone.color;
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)));
    const size = Size(0, 50);
    const padding = EdgeInsets.symmetric(horizontal: 14, vertical: 12);
    const text = TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.1);

    final filled = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? c.withOpacity(0.45) : c,
      ),
      foregroundColor: const WidgetStatePropertyAll(Colors.white),
      overlayColor: WidgetStatePropertyAll(Colors.white.withOpacity(0.12)),
      elevation: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? 0 : 3,
      ),
      shadowColor: WidgetStatePropertyAll(c.withOpacity(0.35)),
      minimumSize: const WidgetStatePropertyAll(size),
      padding: const WidgetStatePropertyAll(padding),
      shape: const WidgetStatePropertyAll(shape),
      textStyle: const WidgetStatePropertyAll(text),
    );

    final secondary = ButtonStyle(
      // Light tint of the popup's colour, so "Cancel" matches the theme too.
      // (Danger popups keep a neutral grey "Cancel".)
      backgroundColor: WidgetStatePropertyAll(
        dark
            ? Colors.white10
            : tone == AppDialogTone.danger
                ? const Color(0xFFF2F4F3)
                : Color.lerp(c, Colors.white, 0.9),
      ),
      foregroundColor: WidgetStateProperty.resolveWith((s) {
        final base = dark
            ? Colors.white70
            : tone == AppDialogTone.danger
                ? HomeDesign.inkSoft
                : Color.lerp(c, HomeDesign.ink, 0.35)!;
        return s.contains(WidgetState.disabled) ? base.withOpacity(0.45) : base;
      }),
      overlayColor: WidgetStatePropertyAll(c.withOpacity(0.08)),
      minimumSize: const WidgetStatePropertyAll(size),
      padding: const WidgetStatePropertyAll(padding),
      shape: const WidgetStatePropertyAll(shape),
      textStyle: const WidgetStatePropertyAll(text),
    );

    final outlined = secondary.copyWith(
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      side: WidgetStatePropertyAll(BorderSide(color: c.withOpacity(0.5), width: 1.4)),
      foregroundColor: WidgetStatePropertyAll(c),
    );

    final themed = theme.copyWith(
      elevatedButtonTheme: ElevatedButtonThemeData(style: filled),
      filledButtonTheme: FilledButtonThemeData(style: filled),
      textButtonTheme: TextButtonThemeData(style: secondary),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlined),
    );

    final Widget layout;
    if (actions.length <= 2) {
      layout = Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: actions[i]),
          ],
        ],
      );
    } else {
      layout = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            actions[i],
          ],
        ],
      );
    }
    return Theme(data: themed, child: layout);
  }
}
