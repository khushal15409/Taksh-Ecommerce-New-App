import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Onboarding screen shown only on first app launch.
///
/// Each step has its own background color so the page itself tints to match
/// the step's theme. The tint is interpolated as the user swipes so the
/// transition between pages feels continuous.
///
/// The illustration is rendered in a responsive, rounded-corner card whose
/// size is derived from the available screen width so the layout looks
/// consistent on small phones, large phones, and tablets.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  /// Height of the top bar holding the logo and Skip.
  static const double _topBarHeight = 72;

  static const List<_OnboardingStep> _steps = [
    // Branded illustrations (Taksh delivery, shopping, home services) in the
    // dashboard's green / orange.
    _OnboardingStep(
      image: 'assets/images/onboarding/onboarding_delivery_bg.jpg',
      titleKey: _TitleKey.title1,
      subtitleKey: _TitleKey.subtitle1,
      backgroundColor: Color(0xFFF1FAEC), // Soft mint white
      accent: Color(0xFF0E7A32),
      aspectRatio: 1034 / 1521,
    ),
    _OnboardingStep(
      image: 'assets/images/onboarding/onboarding_shop_bg.jpg',
      titleKey: _TitleKey.title2,
      subtitleKey: _TitleKey.subtitle2,
      backgroundColor: Color(0xFFFFF5EC), // Soft peach white
      accent: Color(0xFFE85F00),
      aspectRatio: 743 / 1080,
    ),
    _OnboardingStep(
      image: 'assets/images/home/services_hero.png',
      titleKey: _TitleKey.title3,
      subtitleKey: _TitleKey.subtitle3,
      backgroundColor: Color(0xFFEEF8EA), // Soft green white
      accent: Color(0xFF075A22),
      aspectRatio: 312 / 372,
    ),
    _OnboardingStep(
      image: 'assets/images/onboarding/onboarding_payment_bg.jpg',
      titleKey: _TitleKey.title4,
      subtitleKey: _TitleKey.subtitle4,
      backgroundColor: Color(0xFFEFF5FF), // Soft blue white
      accent: Color(0xFF0E7A32),
      aspectRatio: 1040 / 1512,
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _pageOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageScroll);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageScroll() {
    if (!_pageController.hasClients) return;
    final newOffset = _pageController.page ?? 0.0;
    if (newOffset != _pageOffset) {
      setState(() {
        _pageOffset = newOffset;
      });
    }
  }

  bool _isCompleting = false;

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    _isCompleting = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);

    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  /// Linearly interpolate the page background color as the user swipes
  /// between steps so the color crossfades smoothly.
  Color _interpolatedBackgroundColor() {
    final clampedOffset = _pageOffset.clamp(
      0.0,
      (_steps.length - 1).toDouble(),
    );
    final lowerIndex = clampedOffset.floor();
    final upperIndex = (lowerIndex + 1).clamp(0, _steps.length - 1);
    final t = (clampedOffset - lowerIndex).clamp(0.0, 1.0);

    return Color.lerp(
      _steps[lowerIndex].backgroundColor,
      _steps[upperIndex].backgroundColor,
      t,
    )!;
  }

  String _titleFor(_TitleKey key) {
    final l10n = AppLocalizations.of(context)!;
    return switch (key) {
      _TitleKey.title1 => l10n.onboardingTitle1,
      _TitleKey.title2 => l10n.onboardingTitle2,
      _TitleKey.title3 => l10n.onboardingTitle3,
      _TitleKey.title4 => l10n.onboardingTitle4,
      _ => '',
    };
  }

  String _subtitleFor(_TitleKey key) {
    final l10n = AppLocalizations.of(context)!;
    return switch (key) {
      _TitleKey.subtitle1 => l10n.onboardingSubtitle1,
      _TitleKey.subtitle2 => l10n.onboardingSubtitle2,
      _TitleKey.subtitle3 => l10n.onboardingSubtitle3,
      _TitleKey.subtitle4 => l10n.onboardingSubtitle4,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLastPage = _currentPage == _steps.length - 1;
    final backgroundColor = _interpolatedBackgroundColor();

    final bottomReserve = 8 + 8 + 24 + 54 + 24.0;

    return Scaffold(
      body: Container(
        // Fill the whole body: Scaffold hands its body loose constraints, and a
        // Stack without `expand` shrinks to its only non-positioned child (the
        // top bar), which squeezed the page and pushed "Next" to the top.
        width: double.infinity,
        height: double.infinity,
        color: backgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Swipeable content — full-bleed festive artwork fading into the
            // page tint, with the title/subtitle as real widgets below it.
            Positioned.fill(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Column(
                    children: [
                      // Room for the fixed top bar (logo + Skip).
                      const SafeArea(
                        bottom: false,
                        child: SizedBox(height: _topBarHeight),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                          child: _StepArt(step: step),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _titleFor(step.titleKey),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: step.accent,
                                    ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _subtitleFor(step.subtitleKey),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: AppColors.grey600,
                                      height: 1.45,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height:
                            bottomReserve +
                            MediaQuery.of(context).padding.bottom,
                      ),
                    ],
                  );
                },
              ),
            ),

            // Top bar: logo on the left, Skip on the right (never overlapping).
            // Skip fades out on the last page, where "Get Started" finishes.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: _topBarHeight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo/taksh_logo_tight.png',
                              height: 44,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox(height: 44),
                            ),
                          ),
                        ),
                        const Spacer(),
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: isLastPage ? 0 : 1,
                          child: IgnorePointer(
                            ignoring: isLastPage,
                            child: _SkipButton(
                              label: l10n.skip,
                              color: _steps[_currentPage].accent,
                              onPressed: _completeOnboarding,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Page indicator + primary action pinned to the bottom.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PageIndicator(
                      count: _steps.length,
                      currentIndex: _currentPage,
                      activeColor: _steps[_currentPage].accent,
                      inactiveColor: AppColors.grey300,
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _steps[_currentPage].accent,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(54),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isLastPage ? l10n.getStarted : l10n.next,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (!isLastPage) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ],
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
      ),
    );
  }
}

class _OnboardingStep {
  final String image;
  final _TitleKey titleKey;
  final _TitleKey subtitleKey;
  final Color backgroundColor;
  final Color accent;

  /// Width / height of the picture, so the card wraps it exactly and the
  /// whole picture is shown (no cropping, no empty bands).
  final double aspectRatio;

  const _OnboardingStep({
    required this.image,
    required this.titleKey,
    required this.subtitleKey,
    required this.backgroundColor,
    required this.accent,
    required this.aspectRatio,
  });
}

/// The step's illustration in a rounded shadow card. The card takes the
/// picture's own shape (as large as the space allows), so the whole picture
/// is always visible on every screen size.
class _StepArt extends StatelessWidget {
  final _OnboardingStep step;

  const _StepArt({required this.step});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final fallback = Center(
      child: Icon(Icons.image_outlined, size: 56, color: step.accent.withOpacity(0.4)),
    );
    return LayoutBuilder(
      builder: (context, box) {
        const border = 4.0;
        var width = box.maxWidth;
        var height = width / step.aspectRatio;
        if (height > box.maxHeight) {
          height = box.maxHeight;
          width = height * step.aspectRatio;
        }
        if (width <= border * 2 || height <= border * 2) {
          return const SizedBox.shrink();
        }
        // Decode at the size it is drawn: the source pictures are large.
        final cacheWidth = (width * media.devicePixelRatio).round();
        return Center(
          child: Container(
            width: width,
            height: height,
            padding: const EdgeInsets.all(border),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: step.accent.withOpacity(0.20),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: step.image.endsWith('.svg')
                  ? SvgPicture.asset(step.image, fit: BoxFit.contain)
                  : Image.asset(
                      step.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      cacheWidth: cacheWidth,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, __, ___) => fallback,
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Discriminates which title/subtitle string to read from [AppLocalizations].
/// Keeping the key inside the step avoids two parallel lists.
enum _TitleKey {
  title1,
  subtitle1,
  title2,
  subtitle2,
  title3,
  subtitle3,
  title4,
  subtitle4,
}

class _PageIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;
  final Color activeColor;
  final Color inactiveColor;

  const _PageIndicator({
    required this.count,
    required this.currentIndex,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: isActive ? 22 : 8,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

/// "Skip" as a clear pill: white, with a border and an arrow, in the step's
/// accent colour. At least 48dp tall to tap comfortably.
class _SkipButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _SkipButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: StadiumBorder(
          side: BorderSide(color: color.withOpacity(0.35), width: 1.2),
        ),
        elevation: 2,
        shadowColor: Colors.black26,
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 84),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, size: 20, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
