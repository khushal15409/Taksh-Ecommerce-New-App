import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/animated_backdrop.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_state.dart';

/// Splash screen that displays app branding while checking authentication
/// No business logic here - purely reactive to AuthBloc state changes
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _splashCompleted = false;
  bool _authResolved = false;
  AuthState? _authState;

  @override
  void initState() {
    super.initState();
    // Initialize splash cubit (permissions, location, minimum duration)
    context.read<SplashCubit>().initialize();
  }

  void _checkNavigationReady() async {
    // Only navigate when both splash and auth are complete
    if (!_splashCompleted || !_authResolved || _authState == null) return;

    // Check if onboarding has been completed
    final prefs = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool('seenOnboarding') ?? false;

    if (!seenOnboarding) {
      // First launch - show onboarding
      if (mounted) {
        context.go(AppRoutes.onboarding);
      }
      return;
    }

    if (_authState is Authenticated) {
      // User is authenticated, prefetch home data then navigate
      context.read<SplashCubit>().prefetchHomeData().then((_) {
        if (mounted) {
          context.go(AppRoutes.home);
        }
      });
    } else if (_authState is Unauthenticated) {
      // Guest users go directly to home; they can browse freely
      context.go(AppRoutes.home);
    }
    // If still loading, BlocListener will handle navigation
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Listen to SplashCubit state
        BlocListener<SplashCubit, SplashState>(
          listener: (context, state) {
            if (state is SplashCompleted) {
              setState(() => _splashCompleted = true);
              _checkNavigationReady();
            } else if (state is SplashError) {
              // Handle splash error - could show a retry dialog
              setState(() => _splashCompleted = true);
              _checkNavigationReady();
            }
          },
        ),
        // Listen to AuthBloc state
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Authenticated || state is Unauthenticated) {
              setState(() {
                _authResolved = true;
                _authState = state;
              });
              _checkNavigationReady();
            }
          },
        ),
      ],
      // Branding in the dashboard theme: soft green-white page, the logo on a
      // glowing white card, the tagline, what the app offers and a loading bar.
      // Navigation logic above is unchanged.
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF1FAEC), Colors.white, Color(0xFFFFF4E6)],
              stops: [0, 0.55, 1],
            ),
          ),
          child: Stack(
            children: [
              // Soft brand-colour glows in the corners.
              const Positioned(top: -90, right: -70, child: _Glow(size: 260, color: Color(0x330E7A32))),
              const Positioned(bottom: -110, left: -80, child: _Glow(size: 300, color: Color(0x33FB7208))),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    FadeSlideIn(
                      offset: -16,
                      duration: const Duration(milliseconds: 700),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 40),
                        padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: HomeDesign.line),
                          boxShadow: const [
                            BoxShadow(color: Color(0x1F0E7A32), blurRadius: 40, offset: Offset(0, 16)),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/logo/taksh_logo_mark.png',
                              filterQuality: FilterQuality.high,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'All in One Ecommerce, Logistics & Services',
                              textAlign: TextAlign.center,
                              style: HomeDesign.headerSmall.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: HomeDesign.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 300),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _Offer(icon: Icons.storefront_rounded, label: 'Shops', color: HomeDesign.orange),
                          _Offer(icon: Icons.home_repair_service_rounded, label: 'Services', color: HomeDesign.brandGreen),
                          _Offer(icon: Icons.local_shipping_rounded, label: 'Delivery', color: HomeDesign.brandGreenDark),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                    // Branded shopping-cart artwork.
                    Flexible(
                      flex: 6,
                      child: FadeSlideIn(
                        delay: const Duration(milliseconds: 420),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: Image.asset(
                              'assets/images/redesign/splash_art.png',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    const FadeSlideIn(
                      delay: Duration(milliseconds: 500),
                      child: _LoadingBar(),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// A blurred round glow of a brand colour.
class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withAlpha(0)]),
      ),
    );
  }
}

/// "Shops", "Services", "Delivery" pill under the logo.
class _Offer extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Offer({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        border: Border.all(color: HomeDesign.line),
        boxShadow: HomeDesign.softShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: color.withAlpha(28), shape: BoxShape.circle),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 7),
          Text(label, style: HomeDesign.tileLabel.copyWith(fontSize: 12.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// Rounded green progress bar with a small caption.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 150,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: const LinearProgressIndicator(
              minHeight: 6,
              color: HomeDesign.brandGreen,
              backgroundColor: HomeDesign.brandGreenSoft,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('Getting things ready…', style: HomeDesign.caption.copyWith(fontSize: 12)),
      ],
    );
  }
}
