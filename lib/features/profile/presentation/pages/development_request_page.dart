import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/development_request.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/development_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/development_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/development_state.dart';

/// Page for submitting development request (app or web)
class DevelopmentRequestPage extends StatefulWidget {
  final DevelopmentRequestType requestType;

  const DevelopmentRequestPage({super.key, required this.requestType});

  @override
  State<DevelopmentRequestPage> createState() => _DevelopmentRequestPageState();
}

class _DevelopmentRequestPageState extends State<DevelopmentRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isSubmitting = false;

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill mobile and email from authenticated user
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      _mobileController.text = authState.user.mobile;
      _emailController.text = authState.user.email ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_formKey.currentState?.validate() != true) return;

    final request = DevelopmentRequest(
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: _emailController.text.trim(),
      requestType: widget.requestType.value,
      description: _descriptionController.text.trim(),
    );

    context.read<DevelopmentBloc>().add(
      DevelopmentRequestSubmitted(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DevelopmentBloc>(),
      child: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? _pageBackground
            : null,
        appBar: AppBar(
          title: Text(
            widget.requestType.getDisplayName(context),
            style: HomeDesign.headerStrong.copyWith(
              fontSize: 17,
              color: Theme.of(context).brightness == Brightness.light
                  ? HomeDesign.ink
                  : Theme.of(context).appBarTheme.foregroundColor,
            ),
          ),
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Theme.of(context).appBarTheme.backgroundColor,
          surfaceTintColor: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : null,
          foregroundColor: Theme.of(context).brightness == Brightness.light
              ? HomeDesign.ink
              : Theme.of(context).appBarTheme.foregroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: Theme.of(context).brightness == Brightness.light
              ? const Border(bottom: BorderSide(color: HomeDesign.line))
              : null,
        ),
        body: BlocListener<DevelopmentBloc, DevelopmentState>(
          listener: (context, state) {
            if (state is DevelopmentLoading) {
              setState(() => _isSubmitting = true);
            } else if (state is DevelopmentRequestSuccess) {
              setState(() => _isSubmitting = false);
              AppToastMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.secondaryGreen,
                ),
              );
              Navigator.of(context).pop();
            } else if (state is DevelopmentError) {
              setState(() => _isSubmitting = false);
              AppErrorToast.show(context);
            }
          },
          child: Builder(
            builder: (context) {
              final bool isLight =
                  Theme.of(context).brightness == Brightness.light;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Info card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: isLight
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    HomeDesign.brandGreenSoft,
                                    Color(0xFFF6FCF3),
                                  ],
                                )
                              : null,
                          color: isLight
                              ? null
                              : HomeDesign.brandGreen.withOpacity(0.12),
                          borderRadius: HomeDesign.cardRadius,
                          border: Border.all(
                            color: isLight
                                ? HomeDesign.searchBorder
                                : HomeDesign.brandGreen.withOpacity(0.3),
                          ),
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
                              child: Icon(
                                widget.requestType ==
                                        DevelopmentRequestType.appDevelopment
                                    ? Icons.phone_android_rounded
                                    : Icons.web_rounded,
                                color: HomeDesign.brandGreen,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                )!.fillDetailsRequest(
                                  widget.requestType
                                      .getDisplayName(context)
                                      .toLowerCase(),
                                ),
                                style: HomeDesign.body.copyWith(
                                  height: 1.45,
                                  color: isLight
                                      ? HomeDesign.heroInk
                                      : Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Form fields card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isLight
                              ? Colors.white
                              : Theme.of(context).cardColor,
                          borderRadius: HomeDesign.cardRadius,
                          border: Border.all(
                            color: isLight
                                ? HomeDesign.line
                                : Theme.of(context).dividerColor,
                          ),
                          boxShadow: isLight ? _cardShadow : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Name field (optional)
                            _buildTextField(
                              label: AppLocalizations.of(context)!.nameLabel,
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.person_outline_rounded,
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  return Validators.getNameError(context, value);
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            // Mobile field (required, read-only)
                            _buildTextField(
                              label:
                                  '${AppLocalizations.of(context)!.mobileLabel} *',
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              readOnly: true,
                              prefixIcon: Icons.phone_outlined,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppLocalizations.of(
                                    context,
                                  )!.mobileRequired;
                                }
                                return Validators.getPhoneError(context, value);
                              },
                            ),
                            const SizedBox(height: 14),

                            // Email field (required, read-only)
                            _buildTextField(
                              label:
                                  '${AppLocalizations.of(context)!.emailLabel} *',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              readOnly: true,
                              prefixIcon: Icons.email_outlined,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppLocalizations.of(
                                    context,
                                  )!.emailRequired;
                                }
                                return Validators.getEmailError(context, value);
                              },
                            ),
                            const SizedBox(height: 14),

                            // Description field (required)
                            _buildTextField(
                              label:
                                  '${AppLocalizations.of(context)!.descriptionLabel} *',
                              controller: _descriptionController,
                              textInputAction: TextInputAction.done,
                              maxLines: 5,
                              prefixIcon: Icons.notes_rounded,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppLocalizations.of(
                                    context,
                                  )!.descriptionRequired;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),

                            // Required fields note
                            Text(
                              AppLocalizations.of(context)!.requiredFieldsNote,
                              style: HomeDesign.caption.copyWith(
                                fontStyle: FontStyle.italic,
                                color: isLight
                                    ? HomeDesign.inkMuted
                                    : Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Submit button
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => _submit(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: HomeDesign.brandGreen,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: HomeDesign.brandGreen
                                .withOpacity(0.6),
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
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
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                  ),
                                )
                              : Text(
                                  AppLocalizations.of(context)!.submitRequest,
                                  style: HomeDesign.headerStrong.copyWith(
                                    fontSize: 15,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
    int maxLines = 1,
    bool readOnly = false,
    IconData? prefixIcon,
  }) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      maxLines: maxLines,
      readOnly: readOnly,
      style: isLight ? HomeDesign.productName.copyWith(fontSize: 14.5) : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: isLight ? HomeDesign.searchHint : null,
        floatingLabelStyle: isLight
            ? HomeDesign.viewAll.copyWith(fontSize: 13)
            : null,
        alignLabelWithHint: maxLines > 1,
        prefixIcon: prefixIcon == null || maxLines > 1
            ? null
            : Icon(prefixIcon, size: 20, color: HomeDesign.brandGreen),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        filled: true,
        fillColor: readOnly
            ? (Theme.of(context).brightness == Brightness.light
                  ? AppColors.grey100
                  : Theme.of(context).colorScheme.surfaceContainerHighest)
            : (isLight ? Colors.white : Theme.of(context).cardColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isLight
                ? HomeDesign.searchBorder
                : Theme.of(context).dividerColor,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: HomeDesign.brandGreen, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
      ),
    );
  }
}
