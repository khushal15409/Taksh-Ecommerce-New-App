import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/constants/app_constants.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_event.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';

/// Update profile details page for basic user information
class UpdateProfileDetailsPage extends StatefulWidget {
  const UpdateProfileDetailsPage({super.key});

  @override
  State<UpdateProfileDetailsPage> createState() =>
      _UpdateProfileDetailsPageState();
}

class _UpdateProfileDetailsPageState extends State<UpdateProfileDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  String? _selectedBirthday;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AuthBloc>().state;
    if (state is Authenticated) {
      final nameParts = (state.user.name ?? '').trim().split(' ');
      if (nameParts.isNotEmpty) {
        _firstNameController.text = nameParts.first;
        if (nameParts.length > 1) {
          _lastNameController.text = nameParts.sublist(1).join(' ').trim();
        }
      }
      _emailController.text = state.user.email ?? '';
      _mobileController.text = state.user.mobile;
      _selectedBirthday = state.user.birthday;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final initialDate = _selectedBirthday != null
        ? DateTime.tryParse(_selectedBirthday!) ?? DateTime(now.year - 18)
        : DateTime(now.year - 18);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1924),
      lastDate: DateTime(now.year - 1),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: HomeDesign.brandGreen,
              onPrimary: Colors.white,
              onSurface: Theme.of(context).textTheme.bodyLarge!.color!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedBirthday =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;

    setState(() => _isSubmitting = true);
    context.read<AuthBloc>().add(
      AuthUpdateProfileRequested(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
        birthday: _selectedBirthday,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.updateProfileTitle,
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: HomeDesign.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthProfileUpdateSuccess) {
            if (mounted) {
              setState(() => _isSubmitting = false);
              AppToastMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
              Navigator.of(context).pop();
            }
          } else if (state is AuthProfileUpdateFailure) {
            if (mounted) {
              setState(() => _isSubmitting = false);
              AppErrorToast.show(context);
            }
          } else if (state is AuthError) {
            if (mounted) {
              setState(() => _isSubmitting = false);
              AppErrorToast.show(context);
            }
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: HomeDesign.cardRadius,
                    border: Border.all(color: HomeDesign.line),
                    boxShadow: _cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTextField(
                        label: AppLocalizations.of(context)!.firstName,
                        controller: _firstNameController,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            Validators.getNameError(context, value ?? ''),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: AppLocalizations.of(context)!.lastName,
                        controller: _lastNameController,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            Validators.getNameError(context, value ?? ''),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: AppLocalizations.of(context)!.mobileLabel,
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            Validators.getPhoneError(context, value ?? ''),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: AppLocalizations.of(context)!.emailLabel,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            Validators.getEmailError(context, value ?? ''),
                      ),
                      const SizedBox(height: 16),
                      // Birthday picker
                      InkWell(
                        onTap: _pickBirthday,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Birthday',
                            labelStyle: HomeDesign.body.copyWith(
                              color: HomeDesign.inkMuted,
                            ),
                            floatingLabelStyle: HomeDesign.body.copyWith(
                              color: HomeDesign.brandGreen,
                              fontWeight: FontWeight.w800,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 15,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: HomeDesign.searchBorder,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: HomeDesign.searchBorder,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: HomeDesign.brandGreen,
                                width: 1.6,
                              ),
                            ),
                            suffixIcon: Icon(
                              Icons.cake_rounded,
                              color: HomeDesign.brandGreen,
                            ),
                          ),
                          child: Text(
                            _selectedBirthday ?? 'Select your birthday',
                            style: _selectedBirthday != null
                                ? HomeDesign.productName.copyWith(fontSize: 15)
                                : HomeDesign.searchHint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          HomeDesign.brandGreen.withOpacity(0.55),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      textStyle: HomeDesign.headerStrong.copyWith(fontSize: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(AppLocalizations.of(context)!.saveDetails),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      style: HomeDesign.productName.copyWith(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: HomeDesign.body.copyWith(color: HomeDesign.inkMuted),
        floatingLabelStyle: HomeDesign.body.copyWith(
          color: HomeDesign.brandGreen,
          fontWeight: FontWeight.w800,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: HomeDesign.searchBorder),
        ),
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
          borderSide: const BorderSide(color: HomeDesign.discountRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: HomeDesign.discountRed, width: 1.6),
        ),
      ),
    );
  }
}
