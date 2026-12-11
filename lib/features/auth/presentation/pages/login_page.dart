import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/constants/app_constants.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/animated_backdrop.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/utils/logger/logger.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_event.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/referral/presentation/widgets/login_referral_field.dart';

/// Login page with phone number input
/// Uses global AuthBloc - no local BlocProvider needed
class LoginPage extends StatefulWidget {
  /// Optional destination to navigate to after successful login.
  /// Supplied via the `redirectAfter` query parameter by the router guard.
  final String? redirectAfter;

  const LoginPage({super.key, this.redirectAfter});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _log = loggerWithContext({'feature': 'auth', 'page': 'LoginPage'});
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _log.infoWithContext('Login page displayed', {'action': 'init'});
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _handleSendOtp(BuildContext context) {
    _log.debugWithContext('Send OTP button pressed', {'action': 'user_action'});

    if (_formKey.currentState!.validate()) {
      final phone = _phoneController.text.trim();
      _log.infoWithContext('Form validated, dispatching send OTP event', {
        'phone_length': phone.length,
      });
      setState(() => _isLoading = true);
      context.read<AuthBloc>().add(AuthSendOtpRequested(phone));
    } else {
      _log.warnWithContext('Form validation failed', {
        'action': 'validation_error',
      });
    }
  }

  void _handleBrowseAsGuest(BuildContext context) {
    _log.infoWithContext('User chose to browse as guest', {'action': 'guest'});
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          _log.debugWithContext('Auth state changed', {
            'state': state.runtimeType.toString(),
          });

          // Keep the loader up until the screen actually changes: send-OTP
          // emits no AuthLoading, and AuthOtpSent navigates away right after.
          if (state is AuthLoading || state is AuthOtpSent) {
            if (!_isLoading) setState(() => _isLoading = true);
          } else if (_isLoading) {
            setState(() => _isLoading = false);
          }

          if (state is AuthOtpSent) {
            _log.infoWithContext(
              'OTP sent successfully, navigating to verify OTP',
              {'phone_length': state.phone.length},
            );
            // Forward the redirectAfter so the verify page can return the
            // user to their original destination after login.
            final redirectParam = widget.redirectAfter != null
                ? '&redirect_after=${Uri.encodeComponent(widget.redirectAfter!)}'
                : '';
            context.go(
              '${AppRoutes.verifyOtp}?phone=${state.phone}&guest_token=${state.guestToken}$redirectParam',
            );
          }

          if (state is AuthError) {
            AppErrorToast.show(context);
          }
        },
        builder: (context, state) {
          final isDark = theme.brightness == Brightness.dark;
          final surface = isDark ? theme.cardColor : Colors.white;
          final inkColor =
              isDark ? theme.colorScheme.onSurface : HomeDesign.ink;
          final inkSoftColor = isDark
              ? theme.colorScheme.onSurface.withOpacity(0.75)
              : HomeDesign.inkSoft;
          final borderColor =
              isDark ? Colors.white.withOpacity(0.12) : HomeDesign.line;

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        HomeDesign.brandGreenDark.withOpacity(0.45),
                        theme.scaffoldBackgroundColor,
                        theme.scaffoldBackgroundColor,
                      ]
                    : const [
                        Color(0xFFD6F1DC),
                        Color(0xFFF1FAF2),
                        Color(0xFFF4F7F4),
                      ],
                stops: const [0.0, 0.38, 1.0],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: size.height * 0.06),

                          // App logo on a white rounded card
                          Center(
                            child: FadeSlideIn(
                              offset: -16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 26,
                                  vertical: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: borderColor),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x1F0E7A32),
                                      blurRadius: 28,
                                      offset: Offset(0, 10),
                                    ),
                                    BoxShadow(
                                      color: Color(0x0A000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  HomeDesign.logoAsset,
                                  filterQuality: FilterQuality.high,
                                  width: 196,
                                  height: 66,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // "Made in India" tagline pill
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.cardColor.withOpacity(0.85)
                                    : Colors.white.withOpacity(0.92),
                                borderRadius: BorderRadius.circular(
                                  HomeDesign.radiusPill,
                                ),
                                border: Border.all(
                                  color: isDark
                                      ? borderColor
                                      : HomeDesign.searchBorder,
                                ),
                                boxShadow: HomeDesign.softShadow,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: HomeDesign.orange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    AppLocalizations.of(context)!.madeInIndia,
                                    style: HomeDesign.headerSmall.copyWith(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: inkSoftColor,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: HomeDesign.brandGreen,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Login card
                          FadeSlideIn(
                            delay: const Duration(milliseconds: 250),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                20,
                                18,
                                20,
                              ),
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: HomeDesign.cardRadius,
                                border: Border.all(color: borderColor),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 18,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Title with a green icon badge
                                  Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: HomeDesign.brandGreenSoft,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.lock_outline_rounded,
                                          size: 18,
                                          color: HomeDesign.brandGreen,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          AppLocalizations.of(context)!.login,
                                          style:
                                              HomeDesign.headerStrong.copyWith(
                                            fontSize: 22,
                                            color: inkColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.enterPhoneDescription,
                                    style: HomeDesign.body.copyWith(
                                      color: inkSoftColor,
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // Phone number input with +91 prefix chip
                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    maxLength: AppConstants.phoneLength,
                                    enabled: !_isLoading,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(
                                        AppConstants.phoneLength,
                                      ),
                                    ],
                                    style: HomeDesign.headerStrong.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: inkColor,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: AppLocalizations.of(
                                        context,
                                      )!.phoneNumber,
                                      hintStyle: HomeDesign.searchHint,
                                      filled: true,
                                      fillColor: surface,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 16,
                                        horizontal: 12,
                                      ),
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          8,
                                          0,
                                          10,
                                          0,
                                        ),
                                        child: Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 9,
                                          ),
                                          decoration: BoxDecoration(
                                            color: HomeDesign.brandGreenSoft,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.phone_rounded,
                                                color: HomeDesign.brandGreen,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '+91',
                                                style: HomeDesign.headerStrong
                                                    .copyWith(
                                                  fontSize: 14.5,
                                                  color: HomeDesign
                                                      .brandGreenDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: isDark
                                              ? borderColor
                                              : HomeDesign.searchBorder,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: isDark
                                              ? borderColor
                                              : HomeDesign.searchBorder,
                                        ),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: borderColor,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: HomeDesign.brandGreen,
                                          width: 1.6,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                          color: HomeDesign.discountRed,
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                          color: HomeDesign.discountRed,
                                          width: 1.6,
                                        ),
                                      ),
                                      counterText: '',
                                    ),
                                    validator: (value) =>
                                        Validators.getPhoneError(
                                      context,
                                      value ?? '',
                                    ),
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) =>
                                        _handleSendOtp(context),
                                  ),

                                  // Refer & earn: a friend's code (only while it is on).
                                  LoginReferralField(enabled: !_isLoading),

                                  const SizedBox(height: 20),

                                  // Send OTP button
                                  SizedBox(
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: _isLoading
                                          ? null
                                          : () => _handleSendOtp(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: HomeDesign.brandGreen,
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor: HomeDesign
                                            .brandGreen
                                            .withOpacity(0.6),
                                        disabledForegroundColor: Colors.white,
                                        elevation: 0,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  Colors.white,
                                                ),
                                              ),
                                            )
                                          : Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.sendOtp,
                                              style: HomeDesign.headerStrong
                                                  .copyWith(
                                                fontSize: 15.5,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // ── Browse as Guest ──────────────────────────────
                          // Only show when login is not mandatory (i.e. user
                          // navigated here voluntarily, not via a route guard).
                          if (widget.redirectAfter == null) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(color: borderColor),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    'or',
                                    style: HomeDesign.caption,
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: borderColor),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: () => _handleBrowseAsGuest(context),
                                icon: const Icon(
                                  Icons.explore_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  'Browse as Guest',
                                  style: HomeDesign.headerStrong.copyWith(
                                    fontSize: 15,
                                    color: HomeDesign.brandGreen,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: HomeDesign.brandGreen,
                                  backgroundColor: surface,
                                  side: BorderSide(
                                    color: HomeDesign.brandGreen,
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Terms and conditions
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              AppLocalizations.of(context)!.termsAndPrivacy,
                              style: HomeDesign.caption.copyWith(
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  // ── Cancel button (top-left, on top of scroll content) ──
                  // Shown when the user was redirected here from a
                  // GuestAuthWall or inline auth guard (redirectAfter != null).
                  // Uses Navigator.pop to dismiss this pushed page and return
                  // to whatever screen was underneath.
                  if (widget.redirectAfter != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: IconButton(
                        onPressed: () {
                          // Pop this login page off the stack. Works reliably
                          // regardless of whether redirectAfter points to an
                          // auth-required route (which context.go would
                          // redirect back to login).
                          Navigator.of(context).pop();
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: surface,
                          foregroundColor: inkColor,
                          side: BorderSide(color: borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: AppLocalizations.of(context)!.loginCancelButton,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
