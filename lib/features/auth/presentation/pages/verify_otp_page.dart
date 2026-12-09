import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/constants/app_constants.dart';
import 'package:taksh_e_commerce/core/routing/app_router.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_event.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';

/// OTP verification page
class VerifyOtpPage extends StatefulWidget {
  final String phone;
  final String guestToken;

  /// Optional destination to navigate to after successful login.
  final String? redirectAfter;

  const VerifyOtpPage({
    super.key,
    required this.phone,
    required this.guestToken,
    this.redirectAfter,
  });

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();
  bool _isLoading = false;
  int _resendTimer = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _otpFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() => _resendTimer--);
      } else {
        timer.cancel();
      }
    });
  }

  void _handleVerifyOtp() {
    if (_isLoading) return;
    if (_formKey.currentState!.validate()) {
      final otp = _otpController.text.trim();
      setState(() => _isLoading = true);
      context.read<AuthBloc>().add(
        AuthVerifyOtpRequested(
          phone: widget.phone,
          otp: otp,
          guestToken: widget.guestToken,
        ),
      );
    }
  }

  void _handleResendOtp() {
    // Resend OTP logic
    context.read<AuthBloc>().add(AuthSendOtpRequested(widget.phone));
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: HomeDesign.line),
            boxShadow: HomeDesign.softShadow,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: HomeDesign.ink),
            onPressed: () => context.go(AppRoutes.login),
          ),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          // Stay in the loading state through Authenticated: the page
          // navigates away right after, so the button must not flicker back.
          if (state is AuthLoading || state is Authenticated) {
            if (!_isLoading) setState(() => _isLoading = true);
          } else if (_isLoading) {
            setState(() => _isLoading = false);
          }

          if (state is Authenticated) {
            // Navigate to home page or the original destination
            AppToastMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.loginSuccess),
                backgroundColor: AppColors.secondaryGreen,
              ),
            );
            // go(home) + push(destination) so back/swipe returns to home
            // instead of exiting the app (plain go replaces the whole stack).
            AppRouter.navigateAfterAuth(
              GoRouter.of(context),
              redirectAfter: widget.redirectAfter,
            );
          }

          if (state is AuthOtpSent) {
            AppToastMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.otpResentSuccess),
                backgroundColor: AppColors.secondaryGreen,
              ),
            );
          }

          if (state is AuthError) {
            AppErrorToast.show(context);
          }
        },
        builder: (context, state) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFD6F1DC),
                  Color(0xFFF1FAF2),
                  Color(0xFFF4F7F4),
                ],
                stops: [0.0, 0.38, 1.0],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: size.height * 0.05),

                      // App logo on a white rounded card
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: HomeDesign.line),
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
                            width: 150,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // OTP Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: HomeDesign.cardRadius,
                          border: Border.all(color: HomeDesign.line),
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
                            // Icon in a soft green circle
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: HomeDesign.brandGreenSoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.phonelink_ring_rounded,
                                size: 26,
                                color: HomeDesign.brandGreen,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Title
                            Text(
                              AppLocalizations.of(context)!.verifyOtp,
                              style: HomeDesign.headerStrong.copyWith(
                                fontSize: 22,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),

                            // Description
                            Text(
                              AppLocalizations.of(
                                context,
                              )!.enterOtpDescription(widget.phone),
                              style: HomeDesign.body,
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 22),

                            // OTP input: transparent real field on top of
                            // visual digit boxes (keeps controller/validator).
                            Center(
                              child: SizedBox(
                                width: 4 * 58.0 + 3 * 12.0,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      right: 0,
                                      height: 58,
                                      child: IgnorePointer(
                                        child: ValueListenableBuilder<
                                          TextEditingValue
                                        >(
                                          valueListenable: _otpController,
                                          builder: (context, value, _) {
                                            return Row(
                                              children: List.generate(
                                                AppConstants.otpLength,
                                                (i) {
                                                  final filled =
                                                      i < value.text.length;
                                                  final active =
                                                      i == value.text.length;
                                                  final focused = active &&
                                                      _otpFocusNode.hasFocus;
                                                  return Expanded(
                                                    child: AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 150,
                                                      ),
                                                      margin: EdgeInsets.only(
                                                        left: i == 0 ? 0 : 12,
                                                      ),
                                                      alignment:
                                                          Alignment.center,
                                                      decoration: BoxDecoration(
                                                        color: filled
                                                            ? HomeDesign
                                                                .brandGreenSoft
                                                            : Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(14),
                                                        border: Border.all(
                                                          color: focused
                                                              ? HomeDesign
                                                                  .brandGreen
                                                              : filled
                                                                  ? HomeDesign
                                                                      .brandGreen
                                                                      .withOpacity(
                                                                        0.45,
                                                                      )
                                                                  : HomeDesign
                                                                      .searchBorder,
                                                          width: focused
                                                              ? 1.8
                                                              : 1.2,
                                                        ),
                                                        boxShadow: focused
                                                            ? const [
                                                                BoxShadow(
                                                                  color: Color(
                                                                    0x220E7A32,
                                                                  ),
                                                                  blurRadius:
                                                                      10,
                                                                  offset:
                                                                      Offset(
                                                                    0,
                                                                    3,
                                                                  ),
                                                                ),
                                                              ]
                                                            : null,
                                                      ),
                                                      child: (active &&
                                                              _otpFocusNode
                                                                  .hasFocus &&
                                                              !_isLoading)
                                                          ? const _BlinkingCursor()
                                                          : Text(
                                                              filled
                                                                  ? value
                                                                      .text[i]
                                                                  : '',
                                                              style: HomeDesign
                                                                  .headerStrong
                                                                  .copyWith(
                                                                fontSize: 24,
                                                                color: HomeDesign
                                                                    .ink,
                                                              ),
                                                            ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    TextFormField(
                                      controller: _otpController,
                                      focusNode: _otpFocusNode,
                                      keyboardType: TextInputType.number,
                                      maxLength: AppConstants.otpLength,
                                      enabled: !_isLoading,
                                      autofocus: true,
                                      showCursor: false,
                                      enableInteractiveSelection: false,
                                      autofillHints: const [
                                        AutofillHints.oneTimeCode,
                                      ],
                                      style: const TextStyle(
                                        color: Colors.transparent,
                                        fontSize: 24,
                                        height: 1.0,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(
                                          AppConstants.otpLength,
                                        ),
                                      ],
                                      decoration: const InputDecoration(
                                        counterText: '',
                                        // The app theme fills inputs; without
                                        // this the field hides the digit boxes.
                                        filled: false,
                                        fillColor: Colors.transparent,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        disabledBorder: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 17,
                                        ),
                                      ),
                                      validator: (value) =>
                                          Validators.getOtpError(
                                        context,
                                        value ?? '',
                                      ),
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) =>
                                          _handleVerifyOtp(),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),

                            // Verify button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed:
                                    _isLoading ? null : _handleVerifyOtp,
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
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.verifyOtpButton,
                                        style: HomeDesign.headerStrong
                                            .copyWith(
                                          fontSize: 15.5,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 14),
                            const Divider(height: 1, color: HomeDesign.line),
                            const SizedBox(height: 10),

                            // Resend OTP
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.didNotReceiveCode,
                                  style: HomeDesign.body.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                                if (_resendTimer > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: HomeDesign.brandGreenSoft,
                                      borderRadius: BorderRadius.circular(
                                        HomeDesign.radiusPill,
                                      ),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.resendIn(_resendTimer),
                                      style: HomeDesign.caption.copyWith(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: HomeDesign.brandGreenDark,
                                      ),
                                    ),
                                  )
                                else
                                  TextButton(
                                    onPressed:
                                        _isLoading ? null : _handleResendOtp,
                                    style: TextButton.styleFrom(
                                      foregroundColor: HomeDesign.brandGreen,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!.resendOtp,
                                      style: HomeDesign.headerStrong.copyWith(
                                        fontSize: 13.5,
                                        color: _isLoading
                                            ? HomeDesign.inkMuted
                                            : HomeDesign.brandGreen,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


/// Blinking caret shown in the digit box that will receive the next digit.
class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor();

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 26,
        decoration: BoxDecoration(
          color: HomeDesign.brandGreen,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
