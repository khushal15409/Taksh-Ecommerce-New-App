import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';

/// Shared building blocks for the "Join as Delivery Man" and "Open Vendor"
/// lead forms (Profile -> Earnings). Both forms only collect contact details;
/// the Taksh team calls back and completes registration on the panel.
class JoinForm {
  JoinForm._();

  static const Color pageBackground = Color(0xFFF4F7F4);
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// Prefills name / mobile / email from the logged-in account, if any.
  /// Mobile is reduced to its last 10 digits (the API expects exactly 10).
  static void prefillFromAccount(
    BuildContext context, {
    required TextEditingController name,
    required TextEditingController mobile,
    TextEditingController? email,
  }) {
    AuthState? state;
    try {
      state = context.read<AuthBloc>().state;
    } catch (_) {
      return; // No AuthBloc above this route — nothing to prefill.
    }
    if (state is! Authenticated) return;
    final user = state.user;

    if (name.text.isEmpty && (user.name?.trim().isNotEmpty ?? false)) {
      name.text = user.name!.trim();
    }
    final digits = user.mobile.replaceAll(RegExp(r'\D'), '');
    if (mobile.text.isEmpty && digits.length >= 10) {
      mobile.text = digits.substring(digits.length - 10);
    }
    if (email != null &&
        email.text.isEmpty &&
        (user.email?.trim().isNotEmpty ?? false)) {
      email.text = user.email!.trim();
    }
  }

  static String? trimOrNull(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  static PreferredSizeWidget appBar(String title) {
    return AppBar(
      title: Text(title, style: HomeDesign.headerStrong.copyWith(fontSize: 17)),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      foregroundColor: HomeDesign.ink,
      iconTheme: const IconThemeData(color: HomeDesign.ink),
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
    );
  }

  /// Green intro card with an icon and the "our team will call you" text.
  static Widget infoCard({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HomeDesign.brandGreenSoft, const Color(0xFFF6FCF3)],
        ),
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.searchBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: HomeDesign.softShadow,
            ),
            child: Icon(icon, color: HomeDesign.brandGreen, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: HomeDesign.body.copyWith(
                height: 1.45,
                color: HomeDesign.heroInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// White card that holds the form fields.
  static Widget fieldsCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  static InputDecoration decoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
    bool multiline = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: HomeDesign.searchHint,
      floatingLabelStyle: HomeDesign.viewAll.copyWith(fontSize: 13),
      alignLabelWithHint: multiline,
      prefixIcon: prefixIcon == null || multiline
          ? null
          : Icon(prefixIcon, size: 20, color: HomeDesign.brandGreen),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: HomeDesign.searchBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: HomeDesign.brandGreen, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.6),
      ),
    );
  }

  static Widget textField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
    int maxLines = 1,
    int? maxLength,
    IconData? prefixIcon,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      style: HomeDesign.productName.copyWith(fontSize: 14.5),
      decoration: decoration(
        label: label,
        hint: hint,
        prefixIcon: prefixIcon,
        multiline: maxLines > 1,
      ).copyWith(counterText: ''),
    );
  }

  /// 10-digit mobile input formatters.
  static List<TextInputFormatter> get mobileFormatters => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ];

  /// 6-digit pincode input formatters.
  static List<TextInputFormatter> get pincodeFormatters => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ];

  static Widget submitButton({
    required String label,
    required bool loading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: HomeDesign.brandGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: HomeDesign.brandGreen.withOpacity(0.6),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: HomeDesign.headerStrong.copyWith(
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  /// Thank-you dialog shown after a successful submission; closes the form
  /// page when dismissed.
  static Future<void> showThankYou(
    BuildContext context, {
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                color: HomeDesign.brandGreen,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: HomeDesign.body.copyWith(
                height: 1.45,
                color: HomeDesign.heroInk,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              MaterialLocalizations.of(dialogContext).okButtonLabel,
              style: HomeDesign.viewAll.copyWith(fontSize: 15),
            ),
          ),
        ],
      ),
    );
    if (context.mounted) Navigator.of(context).pop();
  }
}
