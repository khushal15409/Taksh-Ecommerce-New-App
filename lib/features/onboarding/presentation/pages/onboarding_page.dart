import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Onboarding screen shown only on first app launch.
///
/// Three steps (fast delivery, shopping, home services), each with its own
/// colour: the page tint, the illustration card, the title, the page dots and
/// the main button all follow the step, and the colours blend while swiping.
///
/// Layout, top to bottom: logo (centred) with a Skip pill on the right, the
/// illustration in a large rounded card, title + subtitle, dots, and a
/// full-width Next / Get Started button.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  /// Width reserved on each side of the logo; the Skip pill sits in the right
  /// one, so it can never overlap the logo.
  static const double _sideSlot = 76;

  static const List<_OnboardingStep> _steps = [
    _OnboardingStep(
      image: 'assets/images/onboarding/onboarding_delivery.svg',
      titleKey: _TitleKey.title1,
      subtitleKey: _TitleKey.subtitle1,
      page: Color(0xFFFFF6F0),
      card: Color(0xFFFDEDE1),
      accent: Color(0xFFF97316),
    ),
    _OnboardingStep(
      image: 'assets/images/onboarding/onboarding_shop.svg',
      titleKey: _TitleKey.title2,
      subtitleKey: _TitleKey.subtitle2,
      page: Color(0xFFF1F8F3),
      card: Color(0xFFE2EFE6),
      accent: Color(0xFF2E7D4F),
    ),
    _OnboardingStep(
      image: 'assets/images/onboarding/onboarding_services.svg',
      titleKey: _TitleKey.title3,
      subtitleKey: _TitleKey.subtitle3,
      page: Color(0xFFF5F2FD),
      card: Color(0xFFECE4FB),
      accent: Color(0xFF7C3AED),
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _pageOffset = 0.0;
  bool _isCompleting = false;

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
      setState(() => _pageOffset = newOffset);
    }
  }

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

  /// Blend a step colour between the two steps around the scroll position.
  Color _blend(Color Function(_OnboardingStep) pick) {
    final offset = _pageOffset.clamp(0.0, (_steps.length - 1).toDouble());
    final lower = offset.floor();
    final upper = (lower + 1).clamp(0, _steps.length - 1);
    final t = (offset - lower).clamp(0.0, 1.0);
    return Color.lerp(pick(_steps[lower]), pick(_steps[upper]), t)!;
  }

  String _titleFor(AppLocalizations l10n, _TitleKey key) => switch (key) {
        _TitleKey.title1 => l10n.onboardingTitle1,
        _TitleKey.title2 => l10n.onboardingTitle2,
        _TitleKey.title3 => l10n.onboardingTitle3,
        _ => '',
      };

  String _subtitleFor(AppLocalizations l10n, _TitleKey key) => switch (key) {
        _TitleKey.subtitle1 => l10n.onboardingSubtitle1,
        _TitleKey.subtitle2 => l10n.onboardingSubtitle2,
        _TitleKey.subtitle3 => l10n.onboardingSubtitle3,
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLastPage = _currentPage == _steps.length - 1;
    final pageColor = _blend((s) => s.page);
    final accent = _blend((s) => s.accent);

    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Logo (centred) + Skip pill ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: SizedBox(
                height: 84,
                child: Row(
                  children: [
                    const SizedBox(width: _sideSlot),
                    const Expanded(child: Center(child: _LogoCard())),
                    SizedBox(
                      width: _sideSlot,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: isLastPage ? 0 : 1,
                          child: IgnorePointer(
                            ignoring: isLastPage,
                            child: _SkipButton(
                              label: l10n.skip,
                              color: accent,
                              onPressed: _completeOnboarding,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Swipeable steps: card + title + subtitle ──
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 14),
                        Expanded(child: _StepCard(step: step)),
                        const SizedBox(height: 22),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            children: [
                              Text(
                                _titleFor(l10n, step.titleKey),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 25,
                                  height: 1.2,
                                  fontWeight: FontWeight.w800,
                                  color: step.accent,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _subtitleFor(l10n, step.subtitleKey),
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  height: 1.5,
                                  color: Color(0xFF6B7178),
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Dots + main button ──
            const SizedBox(height: 14),
            _PageIndicator(
              count: _steps.length,
              currentIndex: _currentPage,
              activeColor: accent,
              inactiveColor: const Color(0xFFDADDE1),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLastPage ? l10n.getStarted : l10n.next,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      if (!isLastPage) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
                    ],
                  ),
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

  /// Page background tint.
  final Color page;

  /// Illustration card fill (a little deeper than [page]).
  final Color card;

  /// Title, dots, Skip and button colour.
  final Color accent;

  const _OnboardingStep({
    required this.image,
    required this.titleKey,
    required this.subtitleKey,
    required this.page,
    required this.card,
    required this.accent,
  });
}

/// Taksh logo on a white rounded card with a soft shadow.
class _LogoCard extends StatelessWidget {
  const _LogoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/logo/taksh_logo_tight.png',
        height: 62,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox(height: 62, width: 120),
      ),
    );
  }
}

/// The step's illustration centred in a large rounded, tinted card.
class _StepCard extends StatelessWidget {
  final _OnboardingStep step;

  const _StepCard({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: step.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: step.accent.withOpacity(0.14)),
      ),
      padding: const EdgeInsets.all(18),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        step.image,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

/// Which title/subtitle string to read from [AppLocalizations].
enum _TitleKey { title1, subtitle1, title2, subtitle2, title3, subtitle3 }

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
          height: 9,
          width: isActive ? 26 : 9,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}

/// "Skip" as a proper pill button: white, accent border and text, 40dp tall.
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
        elevation: 1.5,
        shadowColor: Colors.black26,
        child: InkWell(
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
