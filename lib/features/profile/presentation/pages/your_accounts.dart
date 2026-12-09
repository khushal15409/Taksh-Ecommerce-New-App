import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/bank_detail.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/bank_detail_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/bank_detail_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/bank_detail_state.dart';

class YourAccountsPage extends StatefulWidget {
  const YourAccountsPage({super.key});

  @override
  State<YourAccountsPage> createState() => _YourAccountsPageState();
}

class _YourAccountsPageState extends State<YourAccountsPage> {
  final _formKey = GlobalKey<FormState>();
  final _accountHolderNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _branchNameController = TextEditingController();
  final _upiIdController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _accountHolderNameController.dispose();
    _accountNumberController.dispose();
    _ifscCodeController.dispose();
    _bankNameController.dispose();
    _branchNameController.dispose();
    _upiIdController.dispose();
    super.dispose();
  }

  String? _validateAccountHolderName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Account holder name is required';
    }
    if (value.trim().length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  String? _validateAccountNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Account number is required';
    }
    if (!RegExp(r'^[0-9]{9,18}$').hasMatch(value.trim())) {
      return 'Enter a valid account number (9-18 digits)';
    }
    return null;
  }

  String? _validateIfscCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'IFSC code is required';
    }
    if (!RegExp(
      r'^[A-Z]{4}0[A-Z0-9]{6}$',
    ).hasMatch(value.trim().toUpperCase())) {
      return 'Enter a valid IFSC code (e.g., SBIN0001234)';
    }
    return null;
  }

  String? _validateBankName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bank name is required';
    }
    if (value.trim().length < 3) {
      return 'Bank name must be at least 3 characters';
    }
    return null;
  }

  String? _validateBranchName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Branch name is required';
    }
    if (value.trim().length < 3) {
      return 'Branch name must be at least 3 characters';
    }
    return null;
  }

  String? _validateUpiId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // UPI ID is optional
    }
    if (!RegExp(r'^[\w.-]+@[\w.-]+$').hasMatch(value.trim())) {
      return 'Enter a valid UPI ID (e.g., username@bankname)';
    }
    return null;
  }

  Future<void> _submitForm(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      // Create bank detail params
      final params = BankDetailParams(
        accountHolderName: _accountHolderNameController.text.trim(),
        bankName: _bankNameController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        ifscCode: _ifscCodeController.text.trim().toUpperCase(),
        branchName: _branchNameController.text.trim(),
      );

      // Dispatch save event to BLoC
      context.read<BankDetailBloc>().add(BankDetailSaveRequested(params));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (context) => getIt<BankDetailBloc>(),
      child: BlocConsumer<BankDetailBloc, BankDetailState>(
        listener: (context, state) {
          if (state is BankDetailLoading) {
            setState(() => _isLoading = true);
          } else {
            setState(() => _isLoading = false);
          }

          if (state is BankDetailSaveSuccess) {
            // Show success dialog
            _showSuccessDialog(context, state.bankDetail);
          }

          if (state is BankDetailError) {
            // Show error message
            AppErrorToast.show(context);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: _isLight(theme) ? _pageBackground : null,
            appBar: AppBar(
              title: Text(
                'Your Account',
                style: _isLight(theme)
                    ? HomeDesign.headerStrong.copyWith(fontSize: 17)
                    : HomeDesign.headerStrong.copyWith(
                        fontSize: 17,
                        color: theme.appBarTheme.foregroundColor,
                      ),
              ),
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: _isLight(theme) ? Colors.white : null,
              surfaceTintColor: _isLight(theme) ? Colors.white : null,
              foregroundColor: _isLight(theme) ? HomeDesign.ink : null,
              shape: _isLight(theme)
                  ? const Border(bottom: BorderSide(color: HomeDesign.line))
                  : null,
            ),
            body: _buildForm(theme, context),
          );
        },
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, BankDetail bankDetail) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondaryGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.secondaryGreen,
                size: 64,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Successfully Added!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your account details have been successfully saved.',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  Navigator.of(context).pop(bankDetail);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const Color _pageBackground = Color(0xFFF4F7F4);

  bool _isLight(ThemeData theme) => theme.brightness == Brightness.light;

  /// Styled input used by every field of the form.
  InputDecoration _inputDecoration(
    ThemeData theme, {
    required String label,
    required String hint,
    required IconData icon,
    String? helperText,
  }) {
    final isLight = _isLight(theme);
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13.5),
      labelStyle: isLight
          ? HomeDesign.body.copyWith(color: HomeDesign.inkMuted)
          : null,
      floatingLabelStyle: HomeDesign.body.copyWith(
        color: HomeDesign.brandGreen,
        fontWeight: FontWeight.w800,
      ),
      helperText: helperText,
      helperStyle: isLight ? HomeDesign.caption : null,
      prefixIcon: Icon(icon, color: HomeDesign.brandGreen, size: 21),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HomeDesign.searchBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isLight ? HomeDesign.searchBorder : Colors.grey[700]!,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HomeDesign.brandGreen, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HomeDesign.discountRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HomeDesign.discountRed, width: 1.6),
      ),
      filled: true,
      fillColor: isLight ? Colors.white : Colors.grey[900],
    );
  }

  /// White shadow card with a green icon header, a title and a subtitle.
  Widget _formCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    final isLight = _isLight(theme);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : theme.cardColor,
        borderRadius: HomeDesign.cardRadius,
        border: isLight ? Border.all(color: HomeDesign.line) : null,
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
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: HomeDesign.brandGreen, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: isLight
                      ? HomeDesign.headerStrong
                      : HomeDesign.headerStrong.copyWith(
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: HomeDesign.body.copyWith(
              fontSize: 13,
              color: isLight ? HomeDesign.inkMuted : Colors.grey[400],
            ),
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _buildForm(ThemeData theme, BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Header Section
          _formCard(
            theme,
            icon: Icons.account_balance_rounded,
            title: 'Bank Account Details',
            subtitle:
                'Please provide your bank account details for refunds and payments',
            children: [
              // Account Holder Name
              TextFormField(
                controller: _accountHolderNameController,
                decoration: _inputDecoration(
                  theme,
                  label: 'Account Holder Name *',
                  hint: 'Enter full name as per bank account',
                  icon: Icons.person_outline_rounded,
                ),
                textCapitalization: TextCapitalization.words,
                keyboardType: TextInputType.name,
                validator: _validateAccountHolderName,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                ],
              ),
              const SizedBox(height: 14),

              // Account Number
              TextFormField(
                controller: _accountNumberController,
                decoration: _inputDecoration(
                  theme,
                  label: 'Account Number *',
                  hint: 'Enter your account number',
                  icon: Icons.account_balance_rounded,
                ),
                keyboardType: TextInputType.number,
                validator: _validateAccountNumber,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(18),
                ],
              ),
              const SizedBox(height: 14),

              // IFSC Code
              TextFormField(
                controller: _ifscCodeController,
                decoration: _inputDecoration(
                  theme,
                  label: 'IFSC Code *',
                  hint: 'Enter IFSC code (e.g., SBIN0001234)',
                  icon: Icons.code_rounded,
                ),
                textCapitalization: TextCapitalization.characters,
                keyboardType: TextInputType.text,
                validator: _validateIfscCode,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(11),
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    return newValue.copyWith(text: newValue.text.toUpperCase());
                  }),
                ],
              ),
              const SizedBox(height: 14),

              // Bank Name
              TextFormField(
                controller: _bankNameController,
                decoration: _inputDecoration(
                  theme,
                  label: 'Bank Name *',
                  hint: 'Enter your bank name',
                  icon: Icons.account_balance_rounded,
                ),
                textCapitalization: TextCapitalization.words,
                keyboardType: TextInputType.text,
                validator: _validateBankName,
              ),
              const SizedBox(height: 14),

              // Branch Name
              TextFormField(
                controller: _branchNameController,
                decoration: _inputDecoration(
                  theme,
                  label: 'Branch Name *',
                  hint: 'Enter your branch name',
                  icon: Icons.location_on_rounded,
                ),
                textCapitalization: TextCapitalization.words,
                keyboardType: TextInputType.text,
                validator: _validateBranchName,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // UPI Section
          _formCard(
            theme,
            icon: Icons.payment_rounded,
            title: 'UPI Details (Optional)',
            subtitle: 'You can also provide your UPI ID for faster payments',
            children: [
              // UPI ID
              TextFormField(
                controller: _upiIdController,
                decoration: _inputDecoration(
                  theme,
                  label: 'UPI ID',
                  hint: 'username@bankname',
                  icon: Icons.payment_rounded,
                  helperText: 'Example: yourname@paytm, yourname@phonepe',
                ),
                keyboardType: TextInputType.emailAddress,
                validator: _validateUpiId,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Info Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _isLight(theme)
                  ? HomeDesign.brandGreenSoft
                  : HomeDesign.brandGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: HomeDesign.searchBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  color: HomeDesign.brandGreen,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your account details are secured and will only be used for refunds and payment processing.',
                    style: HomeDesign.body.copyWith(
                      fontSize: 12.5,
                      color: _isLight(theme)
                          ? HomeDesign.brandGreenDark
                          : Colors.green[200],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Submit Button
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _submitForm(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeDesign.brandGreen,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    HomeDesign.brandGreen.withOpacity(0.55),
                disabledForegroundColor: Colors.white,
                elevation: 0,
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
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Save Account Details',
                      style: HomeDesign.headerStrong.copyWith(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
