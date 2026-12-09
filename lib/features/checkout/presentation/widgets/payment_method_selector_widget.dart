import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/checkout/domain/entities/payment_method_selection.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:taksh_e_commerce/features/checkout/presentation/widgets/checkout_section_card.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Widget for selecting payment method (COD or Online)
class PaymentMethodSelectorWidget extends StatefulWidget {
  const PaymentMethodSelectorWidget({super.key});

  @override
  State<PaymentMethodSelectorWidget> createState() =>
      _PaymentMethodSelectorWidgetState();
}

class _PaymentMethodSelectorWidgetState
    extends State<PaymentMethodSelectorWidget> {
  PaymentMethodSelection _selectedMethod = PaymentMethodSelection.cod;

  @override
  void initState() {
    super.initState();
    // Set initial selection from bloc
    _selectedMethod = context.read<CheckoutBloc>().selectedPaymentMethod;
    _loadOptions();
  }

  /// Which methods the admin has left on, e.g. {'standard': {'cod': true, ...}}.
  /// Until it arrives (or if it fails) every method stays shown, as before.
  Map<String, Map<String, bool>> _options = const {};

  Future<void> _loadOptions() async {
    try {
      final response = await GetIt.I<ApiClient>().get(
        ApiConstants.paymentOptions,
      );
      final data = ((response.data as Map)['data'] as Map?) ?? const {};
      final parsed = <String, Map<String, bool>>{
        for (final entry in data.entries)
          entry.key.toString(): {
            'cod': (entry.value as Map)['cod'] != false,
            'online': (entry.value as Map)['online'] != false,
          },
      };
      if (mounted) setState(() => _options = parsed);
    } catch (_) {
      // Keep showing everything; the server still refuses a method that is off.
    }
  }

  bool _isOn(PaymentMethodType type) {
    final express =
        context.read<CheckoutBloc>().selectedDeliveryOption?.isExpress ?? false;
    final flags = _options[express ? 'quick' : 'standard'];
    return flags == null || flags[type.value] != false;
  }

  /// If the chosen method was switched off, move to the one that is left.
  void _fixSelection() {
    if (_isOn(_selectedMethod.type)) return;
    final fallback = _isOn(PaymentMethodType.cod)
        ? PaymentMethodSelection.cod
        : _isOn(PaymentMethodType.online)
        ? PaymentMethodSelection.online
        : null;
    if (fallback == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _selectPaymentMethod(fallback);
    });
  }

  void _selectPaymentMethod(PaymentMethodSelection method) {
    setState(() {
      _selectedMethod = method;
    });
    context.read<CheckoutBloc>().add(SelectPaymentMethodEvent(method));
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the delivery option changes, since the options differ per kind of order.
    context.watch<CheckoutBloc>();
    final codOn = _isOn(PaymentMethodType.cod);
    final onlineOn = _isOn(PaymentMethodType.online);
    if (!codOn && !onlineOn) return const SizedBox.shrink();
    _fixSelection();

    return Container(
      width: double.infinity,
      decoration: checkoutCardDecoration(),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckoutSectionTitle(
          icon: Icons.credit_card_rounded,
          title: AppLocalizations.of(context)!.paymentMethod,
        ),
        const Divider(height: 1, color: HomeDesign.line),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // COD Payment Method
              if (codOn)
              _buildPaymentMethodTile(
                method: PaymentMethodSelection.cod,
                icon: Icons.payments_rounded,
                title: PaymentMethodType.cod.displayName,
                subtitle: PaymentMethodSelection.cod.description,
                isSelected: _selectedMethod.type == PaymentMethodType.cod,
                onTap: () => _selectPaymentMethod(PaymentMethodSelection.cod),
              ),
              if (codOn && onlineOn) const SizedBox(height: 10),
              // Online Payment Method
              if (onlineOn)
              _buildPaymentMethodTile(
                method: PaymentMethodSelection.online,
                icon: Icons.credit_card_rounded,
                title: PaymentMethodType.online.displayName,
                subtitle: PaymentMethodSelection.online.description,
                isSelected: _selectedMethod.type == PaymentMethodType.online,
                onTap: () =>
                    _selectPaymentMethod(PaymentMethodSelection.online),
                trailing: _buildPaymentLogos(),
              ),
            ],
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required PaymentMethodSelection method,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
      onTap: onTap,
      borderRadius: HomeDesign.tileRadius,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
        decoration: checkoutOptionDecoration(selected: isSelected),
        child: Row(
          crossAxisAlignment: trailing != null
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : kCheckoutPageBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? HomeDesign.brandGreen : HomeDesign.inkSoft,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: HomeDesign.productName.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? HomeDesign.brandGreenDark
                          : HomeDesign.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: HomeDesign.caption,
                  ),
                  if (trailing != null) ...[
                    const SizedBox(height: 8),
                    trailing,
                  ],
                ],
              ),
            ),
            // Radio indicator (the whole tile is tappable)
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(top: trailing != null ? 8 : 0),
              child: Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: isSelected
                    ? HomeDesign.brandGreen
                    : HomeDesign.inkMuted,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildPaymentLogos() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _buildPaymentLogo('Razorpay', Icons.bolt_rounded, Colors.blue.shade700),
        _buildPaymentLogo('Cards', Icons.credit_card_rounded, Colors.green.shade700),
        _buildPaymentLogo(
          'UPI',
          Icons.account_balance_rounded,
          Colors.orange.shade700,
        ),
        _buildPaymentLogo(
          'Wallets',
          Icons.account_balance_wallet_rounded,
          Colors.purple.shade700,
        ),
      ],
    );
  }

  Widget _buildPaymentLogo(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
