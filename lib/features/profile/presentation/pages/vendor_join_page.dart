import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/vendor_join_request.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/vendor_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/vendor_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/vendor_state.dart';
import 'package:taksh_e_commerce/features/profile/presentation/widgets/join_form_widgets.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Open Vendor" lead form (Profile -> Earnings).
///
/// Collects contact and business basics only — no documents. The Taksh team
/// calls the applicant and completes the registration on the vendor panel.
class VendorJoinPage extends StatelessWidget {
  const VendorJoinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<VendorBloc>(),
      child: const _VendorJoinView(),
    );
  }
}

class _VendorJoinView extends StatefulWidget {
  const _VendorJoinView();

  @override
  State<_VendorJoinView> createState() => _VendorJoinViewState();
}

class _VendorJoinViewState extends State<_VendorJoinView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _businessCategoryController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      JoinForm.prefillFromAccount(
        context,
        name: _nameController,
        mobile: _mobileController,
        email: _emailController,
      );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _businessNameController.dispose();
    _businessCategoryController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) return;

    final request = VendorJoinRequest(
      name: _nameController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: JoinForm.trimOrNull(_emailController),
      businessName: _businessNameController.text.trim(),
      businessCategory: JoinForm.trimOrNull(_businessCategoryController),
      city: _cityController.text.trim(),
      pincode: JoinForm.trimOrNull(_pincodeController),
      address: JoinForm.trimOrNull(_addressController),
      description: JoinForm.trimOrNull(_descriptionController),
    );

    context.read<VendorBloc>().add(VendorJoinRequestSubmitted(request: request));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, JoinForm.pageBackground),
      appBar: JoinForm.appBar(l10n.joinVendorTitle),
      body: BlocConsumer<VendorBloc, VendorState>(
        listener: (context, state) {
          if (state is VendorJoinRequestSuccess) {
            final msg = state.message.trim().isNotEmpty
                ? state.message
                : l10n.joinRequestThankYou;
            JoinForm.showThankYou(context, message: msg);
          } else if (state is VendorError) {
            AppErrorToast.show(context);
          }
        },
        builder: (context, state) {
          final loading = state is VendorLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JoinForm.infoCard(
                    icon: Icons.storefront_rounded,
                    text: l10n.vendorLeadInfo,
                  ),
                  const SizedBox(height: 12),
                  JoinForm.fieldsCard(
                    children: [
                      JoinForm.textField(
                        label: '${l10n.businessNameLabel} *',
                        controller: _businessNameController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        prefixIcon: Icons.store_rounded,
                        maxLength: 255,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.businessNameRequired
                            : null,
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: l10n.businessCategoryLabel,
                        hint: l10n.businessCategoryHint,
                        controller: _businessCategoryController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        prefixIcon: Icons.category_outlined,
                        maxLength: 150,
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: '${l10n.vendorOwnerName} *',
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        prefixIcon: Icons.person_outline_rounded,
                        maxLength: 255,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return l10n.nameRequired;
                          }
                          return Validators.getNameError(context, v);
                        },
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: '${l10n.mobileLabel} *',
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.phone_outlined,
                        inputFormatters: JoinForm.mobileFormatters,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return l10n.mobileRequired;
                          }
                          return Validators.getPhoneError(context, v);
                        },
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: l10n.emailLabel,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.email_outlined,
                        maxLength: 255,
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            return Validators.getEmailError(context, v.trim());
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: '${l10n.city} *',
                        controller: _cityController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        prefixIcon: Icons.location_city_rounded,
                        maxLength: 100,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.cityRequired
                            : null,
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: l10n.pincodeLabel,
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.pin_drop_outlined,
                        inputFormatters: JoinForm.pincodeFormatters,
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            if (v.trim().length != 6) {
                              return l10n.pincodeInvalidLength;
                            }
                            if (!Validators.isValidPincode(v)) {
                              return l10n.pincodeInvalidFormat;
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: l10n.addressLabel,
                        controller: _addressController,
                        textInputAction: TextInputAction.next,
                        maxLines: 3,
                        maxLength: 500,
                      ),
                      const SizedBox(height: 14),
                      JoinForm.textField(
                        label: l10n.descriptionLabel,
                        controller: _descriptionController,
                        textInputAction: TextInputAction.done,
                        maxLines: 4,
                        maxLength: 2000,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.requiredFieldsNote,
                        style: HomeDesign.caption.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  JoinForm.submitButton(
                    label: l10n.submitRequest,
                    loading: loading,
                    onPressed: _submit,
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
