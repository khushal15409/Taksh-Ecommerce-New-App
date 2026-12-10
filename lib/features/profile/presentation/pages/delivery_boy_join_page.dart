import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/delivery_boy_join_request.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/delivery_boy_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/delivery_boy_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/delivery_boy_state.dart';

/// Page for joining as a delivery boy
class DeliveryBoyJoinPage extends StatefulWidget {
  const DeliveryBoyJoinPage({super.key});

  @override
  State<DeliveryBoyJoinPage> createState() => _DeliveryBoyJoinPageState();
}

class _DeliveryBoyJoinPageState extends State<DeliveryBoyJoinPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isSubmitting = false;

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (_formKey.currentState?.validate() != true) return;

    final request = DeliveryBoyJoinRequest(
      name: _nameController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      pincode: _pincodeController.text.trim().isEmpty
          ? null
          : _pincodeController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );

    context.read<DeliveryBoyBloc>().add(
      DeliveryBoyJoinRequestSubmitted(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DeliveryBoyBloc>(),
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, _pageBackground),
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.joinDeliveryManTitle,
            style: HomeDesign.headerStrong.copyWith(fontSize: 17),
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          foregroundColor: HomeDesign.ink,
          iconTheme: const IconThemeData(color: HomeDesign.ink),
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
        ),
        body: BlocListener<DeliveryBoyBloc, DeliveryBoyState>(
          listener: (context, state) {
            if (state is DeliveryBoyLoading) {
              setState(() => _isSubmitting = true);
            } else if (state is DeliveryBoyJoinRequestSuccess) {
              setState(() => _isSubmitting = false);
              AppToastMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.secondaryGreen,
                ),
              );
              Navigator.of(context).pop();
            } else if (state is DeliveryBoyError) {
              setState(() => _isSubmitting = false);
              AppErrorToast.show(context);
            }
          },
          child: Builder(
            builder: (context) {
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
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              HomeDesign.brandGreenSoft,
                              Color(0xFFF6FCF3),
                            ],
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
                              child: Icon(
                                Icons.delivery_dining_rounded,
                                color: HomeDesign.brandGreen,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                )!.fillDetailsDelivery,
                                style: HomeDesign.body.copyWith(
                                  height: 1.45,
                                  color: HomeDesign.heroInk,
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
                          color: Colors.white,
                          borderRadius: HomeDesign.cardRadius,
                          border: Border.all(color: HomeDesign.line),
                          boxShadow: _cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Name field (required)
                            _buildTextField(
                              label:
                                  '${AppLocalizations.of(context)!.nameLabel} *',
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.person_outline_rounded,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppLocalizations.of(
                                    context,
                                  )!.nameRequired;
                                }
                                return Validators.getNameError(context, value);
                              },
                            ),
                            const SizedBox(height: 14),

                            // Mobile field (required)
                            _buildTextField(
                              label:
                                  '${AppLocalizations.of(context)!.mobileLabel} *',
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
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

                            // Email field (optional)
                            _buildTextField(
                              label: AppLocalizations.of(context)!.emailLabel,
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.email_outlined,
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  return Validators.getEmailError(
                                    context,
                                    value,
                                  );
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            // Address field (optional)
                            _buildTextField(
                              label: AppLocalizations.of(context)!.addressLabel,
                              controller: _addressController,
                              textInputAction: TextInputAction.next,
                              maxLines: 3,
                            ),
                            const SizedBox(height: 14),

                            // Pincode field (optional)
                            _buildTextField(
                              label: AppLocalizations.of(context)!.pincodeLabel,
                              controller: _pincodeController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.pin_drop_outlined,
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  if (value.length != 6) {
                                    return AppLocalizations.of(
                                      context,
                                    )!.pincodeInvalidLength;
                                  }
                                  if (!RegExp(r'^\d+$').hasMatch(value)) {
                                    return AppLocalizations.of(
                                      context,
                                    )!.pincodeInvalidFormat;
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            // Description field (optional)
                            _buildTextField(
                              label:
                                  AppLocalizations.of(context)!.descriptionLabel,
                              controller: _descriptionController,
                              textInputAction: TextInputAction.done,
                              maxLines: 4,
                            ),
                            const SizedBox(height: 10),

                            // Required fields note
                            Text(
                              AppLocalizations.of(context)!.requiredFieldsNote,
                              style: HomeDesign.caption.copyWith(
                                fontStyle: FontStyle.italic,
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
    IconData? prefixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      maxLines: maxLines,
      style: HomeDesign.productName.copyWith(fontSize: 14.5),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: HomeDesign.searchHint,
        floatingLabelStyle: HomeDesign.viewAll.copyWith(fontSize: 13),
        alignLabelWithHint: maxLines > 1,
        prefixIcon: prefixIcon == null || maxLines > 1
            ? null
            : Icon(prefixIcon, size: 20, color: HomeDesign.brandGreen),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: HomeDesign.searchBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: HomeDesign.brandGreen,
            width: 1.6,
          ),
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
