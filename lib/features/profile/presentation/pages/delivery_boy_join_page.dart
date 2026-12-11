import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/delivery_boy_join_request.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/delivery_boy_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/delivery_boy_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/delivery_boy_state.dart';
import 'package:taksh_e_commerce/features/profile/presentation/widgets/join_form_widgets.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Join as Delivery Man" lead form (Profile -> Earnings).
///
/// Collects contact details only. The Taksh team calls the applicant and
/// registers them as a delivery man in the admin panel.
class DeliveryBoyJoinPage extends StatelessWidget {
  const DeliveryBoyJoinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DeliveryBoyBloc>(),
      child: const _DeliveryBoyJoinView(),
    );
  }
}

class _DeliveryBoyJoinView extends StatefulWidget {
  const _DeliveryBoyJoinView();

  @override
  State<_DeliveryBoyJoinView> createState() => _DeliveryBoyJoinViewState();
}

class _DeliveryBoyJoinViewState extends State<_DeliveryBoyJoinView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();

  /// API values: motorcycle, scooter, bicycle, none.
  String? _vehicleType;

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
    _cityController.dispose();
    _pincodeController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) return;

    final request = DeliveryBoyJoinRequest(
      name: _nameController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: JoinForm.trimOrNull(_emailController),
      city: JoinForm.trimOrNull(_cityController),
      pincode: JoinForm.trimOrNull(_pincodeController),
      address: JoinForm.trimOrNull(_addressController),
      vehicleType: _vehicleType,
      description: JoinForm.trimOrNull(_descriptionController),
    );

    context
        .read<DeliveryBoyBloc>()
        .add(DeliveryBoyJoinRequestSubmitted(request: request));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final vehicles = <String, String>{
      'motorcycle': l10n.vehicleMotorcycle,
      'scooter': l10n.vehicleScooter,
      'bicycle': l10n.vehicleBicycle,
      'none': l10n.vehicleNone,
    };

    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, JoinForm.pageBackground),
      appBar: JoinForm.appBar(l10n.joinDeliveryManTitle),
      body: BlocConsumer<DeliveryBoyBloc, DeliveryBoyState>(
        listener: (context, state) {
          if (state is DeliveryBoyJoinRequestSuccess) {
            JoinForm.showThankYou(context, message: l10n.joinRequestThankYou);
          } else if (state is DeliveryBoyError) {
            AppErrorToast.show(context);
          }
        },
        builder: (context, state) {
          final loading = state is DeliveryBoyLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  JoinForm.infoCard(
                    icon: Icons.delivery_dining_rounded,
                    text: l10n.deliveryLeadInfo,
                  ),
                  const SizedBox(height: 12),
                  JoinForm.fieldsCard(
                    children: [
                      JoinForm.textField(
                        label: '${l10n.nameLabel} *',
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
                      DropdownButtonFormField<String>(
                        initialValue: _vehicleType,
                        isExpanded: true,
                        decoration: JoinForm.decoration(
                          label: l10n.vehicleTypeLabel,
                          prefixIcon: Icons.two_wheeler_rounded,
                        ),
                        style: HomeDesign.productName.copyWith(fontSize: 14.5),
                        items: vehicles.entries
                            .map(
                              (e) => DropdownMenuItem<String>(
                                value: e.key,
                                child: Text(e.value),
                              ),
                            )
                            .toList(),
                        onChanged: loading
                            ? null
                            : (v) => setState(() => _vehicleType = v),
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
