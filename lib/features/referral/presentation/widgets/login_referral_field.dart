import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/referral/data/referral_api.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Have a referral code?" on the login screen. Shown only while refer & earn
/// is on; the code typed is sent with the OTP verification (PendingReferral).
class LoginReferralField extends StatefulWidget {
  final bool enabled;

  const LoginReferralField({super.key, this.enabled = true});

  @override
  State<LoginReferralField> createState() => _LoginReferralFieldState();
}

class _LoginReferralFieldState extends State<LoginReferralField> {
  final _controller = TextEditingController();
  bool _available = false;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    final pending = PendingReferral.code;
    if (pending != null && pending.isNotEmpty) {
      _controller.text = pending;
      _open = true;
    }
    ReferralApi().isEnabled().then((on) {
      if (mounted) setState(() => _available = on);
      if (!on) PendingReferral.code = null;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_available) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: !_open
            ? Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: widget.enabled ? () => setState(() => _open = true) : null,
                  icon: Icon(Icons.card_giftcard_rounded, size: 18, color: HomeDesign.brandGreen),
                  label: Text(
                    l10n.referHaveCode,
                    style: TextStyle(color: HomeDesign.brandGreen, fontWeight: FontWeight.w700),
                  ),
                ),
              )
            : TextField(
                controller: _controller,
                enabled: widget.enabled,
                textCapitalization: TextCapitalization.characters,
                maxLength: 20,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  _UpperCase(),
                ],
                onChanged: (v) => PendingReferral.code = v.trim(),
                style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
                decoration: InputDecoration(
                  hintText: l10n.referLoginCodeHint,
                  counterText: '',
                  prefixIcon: Icon(Icons.card_giftcard_rounded, color: HomeDesign.brandGreen),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      PendingReferral.code = null;
                      setState(() => _open = false);
                    },
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: HomeDesign.searchBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: HomeDesign.brandGreen, width: 1.6),
                  ),
                ),
              ),
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
