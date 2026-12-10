import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:taksh_e_commerce/core/constants/app_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/utils/validators.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';
import 'package:taksh_e_commerce/features/address/presentation/pages/map_picker_page.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/vendor_join_request.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/vendor_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/vendor_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/vendor_state.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Page for joining as a vendor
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
  final _picker = ImagePicker();

  // Owner Details
  final _ownerNameController = TextEditingController();
  final _ownerAddressController = TextEditingController();
  final _ownerPincodeController = TextEditingController();
  final _ownerMobileController = TextEditingController();
  final _ownerEmailController = TextEditingController();
  Location? _ownerLocation;
  XFile? _ownerImage;

  // Shop Details
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _shopPincodeController = TextEditingController();
  Location? _shopLocation;
  final List<XFile> _shopImages = [];

  /// Backend expects numeric state/city IDs (no picker API yet).
  /// Same placeholder approach as address registration.
  static const int _defaultStateId = 1;
  static const int _defaultCityId = 1;

  // Documents — saved from bottom sheets
  String? _aadharNumber;
  XFile? _aadharDocument;
  String? _panNumber;
  XFile? _panDocument;
  String? _bankAccountNumber;
  String? _bankIfscCode;
  String? _bankName;
  XFile? _bankDocument;
  String? _gstNumber;
  XFile? _gstDocument;
  XFile? _nonGstCertificate;
  XFile? _msmeCertificate;
  XFile? _fssaiCertificate;
  XFile? _shopAgreement;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _ownerNameController.dispose();
    _ownerAddressController.dispose();
    _ownerPincodeController.dispose();
    _ownerMobileController.dispose();
    _ownerEmailController.dispose();
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _shopPincodeController.dispose();
    super.dispose();
  }

  // ── helpers ───────────────────────────────────────────────────────────────

  Future<void> _pickImage(List<XFile> list, {required int maxCount}) async {
    if (list.length >= maxCount) return;
    final source = await _showImageSourceDialog();
    if (source == null) return;
    final file = await _picker.pickImage(source: source, imageQuality: 80);
    if (file != null) setState(() => list.add(file));
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt_rounded, color: HomeDesign.brandGreen),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_rounded, color: HomeDesign.brandGreen),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<XFile?> _pickDocument() async {
    final source = await _showImageSourceDialog();
    if (source == null) return null;
    return _picker.pickImage(source: source, imageQuality: 85);
  }

  Future<void> _pickLocation({
    required Location? current,
    required void Function(Location) onPicked,
  }) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MapPickerPage(initialLocation: current),
      ),
    );
    if (result != null && result is Map) {
      final location = result['location'] as Location?;
      if (location != null) {
        setState(() => onPicked(location));
      }
    }
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;

    final l10n = AppLocalizations.of(context)!;

    if (_ownerLocation == null) {
      _showError(l10n.vendorOwnerLocationRequired);
      return;
    }
    if (_ownerImage == null) {
      _showError(l10n.vendorOwnerImageRequired);
      return;
    }
    if (_shopLocation == null) {
      _showError(l10n.vendorShopLocationRequired);
      return;
    }
    if (_shopImages.isEmpty) {
      _showError(l10n.vendorShopImagesRequired);
      return;
    }
    if (_aadharNumber == null ||
        _aadharNumber!.isEmpty ||
        _aadharDocument == null) {
      _showError(l10n.vendorAadhaarFileRequired);
      return;
    }
    if (_panNumber == null || _panNumber!.isEmpty || _panDocument == null) {
      _showError(l10n.vendorPanFileRequired);
      return;
    }
    if (_bankAccountNumber == null ||
        _bankIfscCode == null ||
        _bankName == null ||
        _bankDocument == null) {
      _showError(l10n.vendorBankFileRequired);
      return;
    }
    // API: gst_file required when non_gst_file missing, and vice versa.
    if (_gstDocument == null && _nonGstCertificate == null) {
      _showError(l10n.vendorGstOrNonGstRequired);
      return;
    }
    if (_fssaiCertificate == null) {
      _showError(l10n.vendorFssaiFileRequired);
      return;
    }

    final shopName = _shopNameController.text.trim();
    final shopAddress = _shopAddressController.text.trim();
    final shopPincode = _shopPincodeController.text.trim();
    final ownerName = _ownerNameController.text.trim();
    final ownerAddress = _ownerAddressController.text.trim();
    final ownerPincode = _ownerPincodeController.text.trim();

    // vendor_name / address / pincode map from shop (matches Postman payload).
    final request = VendorJoinRequest(
      vendorName: shopName,
      address: shopAddress,
      pincode: shopPincode,
      stateId: _defaultStateId,
      cityId: _defaultCityId,
      shopName: shopName,
      shopAddress: shopAddress,
      shopPincode: shopPincode,
      shopLatitude: _shopLocation?.latitude,
      shopLongitude: _shopLocation?.longitude,
      shopImagePaths: _shopImages.map((f) => f.path).toList(),
      ownerName: ownerName,
      ownerAddress: ownerAddress,
      ownerPincode: ownerPincode,
      ownerLatitude: _ownerLocation?.latitude,
      ownerLongitude: _ownerLocation?.longitude,
      mobileNumber: _ownerMobileController.text.trim(),
      email: _ownerEmailController.text.trim(),
      ownerImagePath: _ownerImage?.path,
      aadhaarNumber: _aadharNumber!,
      aadhaarFilePath: _aadharDocument?.path,
      panNumber: _panNumber,
      panFilePath: _panDocument?.path,
      bankAccountNumber: _bankAccountNumber,
      ifscCode: _bankIfscCode,
      bankName: _bankName,
      bankFilePath: _bankDocument?.path,
      gstNumber: _gstNumber,
      gstFilePath: _gstDocument?.path,
      nonGstFilePath: _nonGstCertificate?.path,
      msmeFilePath: _msmeCertificate?.path,
      fssaiFilePath: _fssaiCertificate?.path,
      shopAgreementFilePath: _shopAgreement?.path,
    );

    context.read<VendorBloc>().add(
      VendorJoinRequestSubmitted(request: request),
    );
  }

  void _showError(String msg) {
    AppToastMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  // ── document status helpers ───────────────────────────────────────────────

  bool get _aadharSaved => _aadharNumber != null && _aadharDocument != null;
  bool get _panSaved => _panNumber != null && _panDocument != null;
  bool get _bankSaved =>
      _bankAccountNumber != null &&
      _bankIfscCode != null &&
      _bankName != null &&
      _bankDocument != null;
  bool get _gstSaved =>
      (_gstNumber != null &&
          _gstNumber!.isNotEmpty &&
          _gstDocument != null) ||
      _nonGstCertificate != null;

  // ══ BUILD ══════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<VendorBloc, VendorState>(
      listener: (context, state) {
        if (state is VendorLoading) {
          setState(() => _isSubmitting = true);
        } else if (state is VendorJoinRequestSuccess) {
          setState(() => _isSubmitting = false);
          AppToastMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.vendorJoinSuccess),
              backgroundColor: AppColors.secondaryGreen,
            ),
          );
          Navigator.of(context).pop();
        } else if (state is VendorError) {
          setState(() => _isSubmitting = false);
          _showError(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppBackground.scaffold(context, const Color(0xFFF4F7F4)),
        appBar: AppBar(
          title: Text(
            l10n.joinAsVendorTitle,
            style: HomeDesign.headerStrong.copyWith(fontSize: 17),
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          foregroundColor: HomeDesign.ink,
          iconTheme: const IconThemeData(color: HomeDesign.ink),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.defaultPadding - 2,
              14,
              AppConstants.defaultPadding - 2,
              14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info card
                _buildInfoCard(l10n),
                const SizedBox(height: 12),

                // ── Owner Details ────────────────────────────────────────────
                _formCard(
                  children: [
                    _buildSectionHeader(
                      icon: Icons.person_rounded,
                      title: '${l10n.vendorOwnerDetails} *',
                      subtitle: l10n.vendorOwnerDetailsSubtitle,
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorOwnerName,
                      icon: Icons.person_outline_rounded,
                      hint: l10n.vendorOwnerNameHint,
                      controller: _ownerNameController,
                      isRequired: true,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorOwnerNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorOwnerAddress,
                      icon: Icons.home_outlined,
                      hint: l10n.vendorOwnerAddressHint,
                      controller: _ownerAddressController,
                      isRequired: true,
                      maxLines: 3,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorOwnerAddressRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorOwnerPincode,
                      icon: Icons.pin_drop_outlined,
                      hint: l10n.vendorOwnerPincodeHint,
                      controller: _ownerPincodeController,
                      isRequired: true,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorOwnerPincodeRequired;
                        }
                        if (!RegExp(r'^\d{6}$').hasMatch(v.trim())) {
                          return AppLocalizations.of(context)!.pincodeInvalidLength;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Owner Location picker
                    _buildLocationRow(
                      label: l10n.vendorOwnerLocation,
                      location: _ownerLocation,
                      onTap: () => _pickLocation(
                        current: _ownerLocation,
                        onPicked: (loc) => _ownerLocation = loc,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorMobileNumber,
                      icon: Icons.phone_outlined,
                      hint: l10n.vendorMobileNumberHint,
                      controller: _ownerMobileController,
                      isRequired: true,
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorMobileNumberRequired;
                        }
                        return Validators.getPhoneError(context, v.trim());
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorEmailId,
                      icon: Icons.mail_outline_rounded,
                      hint: l10n.vendorEmailIdHint,
                      controller: _ownerEmailController,
                      isRequired: true,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorEmailRequired;
                        }
                        return Validators.getEmailError(context, v.trim());
                      },
                    ),
                    const SizedBox(height: 16),

                    // Owner Image (single)
                    _buildFileUploadSection(
                      label: l10n.vendorOwnerImage,
                      subtitle: l10n.vendorOwnerImageSubtitle,
                      file: _ownerImage,
                      onTap: () async {
                        final file = await _pickDocument();
                        if (file != null) setState(() => _ownerImage = file);
                      },
                      onRemove: () => setState(() => _ownerImage = null),
                      uploadLabel: l10n.vendorUploadDocument,
                      uploadHint: l10n.vendorUploadDocumentHint,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Shop Details ────────────────────────────────────────────
                _formCard(
                  children: [
                    _buildSectionHeader(
                      icon: Icons.storefront_rounded,
                      title: '${l10n.vendorShopDetails} *',
                      subtitle: l10n.vendorShopDetailsSubtitle,
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorShopName,
                      icon: Icons.storefront_outlined,
                      hint: l10n.vendorShopNameHint,
                      controller: _shopNameController,
                      isRequired: true,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorShopNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorShopAddress,
                      icon: Icons.location_city_outlined,
                      hint: l10n.vendorShopAddressHint,
                      controller: _shopAddressController,
                      isRequired: true,
                      maxLines: 3,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorShopAddressRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildTextField(
                      label: l10n.vendorShopPincode,
                      icon: Icons.pin_drop_outlined,
                      hint: l10n.vendorShopPincodeHint,
                      controller: _shopPincodeController,
                      isRequired: true,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.vendorShopPincodeRequired;
                        }
                        if (!RegExp(r'^\d{6}$').hasMatch(v.trim())) {
                          return AppLocalizations.of(context)!.pincodeInvalidLength;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Shop Location picker
                    _buildLocationRow(
                      label: l10n.vendorShopLocation,
                      location: _shopLocation,
                      onTap: () => _pickLocation(
                        current: _shopLocation,
                        onPicked: (loc) => _shopLocation = loc,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Shop Images
                    _buildImageSection(
                      label: l10n.vendorShopImages,
                      subtitle: l10n.vendorShopImagesSubtitle,
                      images: _shopImages,
                      maxCount: 5,
                      addLabel: l10n.vendorAddImage,
                      onAdd: () => _pickImage(_shopImages, maxCount: 5),
                      onRemove: (i) => setState(() => _shopImages.removeAt(i)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Documents ────────────────────────────────────────────────
                _formCard(
                  children: [
                    _buildSectionHeader(
                      icon: Icons.folder_copy_rounded,
                      title: '${l10n.vendorDocuments} *',
                      subtitle: l10n.vendorDocumentsSubtitle,
                    ),
                    const SizedBox(height: 16),

                    // Document rows
                    _buildDocumentRow(
                      icon: Icons.badge_rounded,
                      title: l10n.vendorAadharCard,
                      isSaved: _aadharSaved,
                      onTap: () => _showAadharSheet(l10n),
                    ),
                    const SizedBox(height: 12),
                    _buildDocumentRow(
                      icon: Icons.credit_card_rounded,
                      title: l10n.vendorPanCard,
                      isSaved: _panSaved,
                      onTap: () => _showPanSheet(l10n),
                    ),
                    const SizedBox(height: 12),
                    _buildDocumentRow(
                      icon: Icons.account_balance_rounded,
                      title: l10n.vendorBankAccount,
                      isSaved: _bankSaved,
                      onTap: () => _showBankSheet(l10n),
                    ),
                    const SizedBox(height: 12),
                    _buildDocumentRow(
                      icon: Icons.receipt_long_rounded,
                      title: l10n.vendorGstNumber,
                      isSaved: _gstSaved,
                      onTap: () => _showGstSheet(l10n),
                    ),
                    const SizedBox(height: 24),

                    // Non-GST Certificate
                    _buildFileUploadSection(
                      label: l10n.vendorNonGstCertificate,
                      subtitle: l10n.vendorNonGstCertificateSubtitle,
                      file: _nonGstCertificate,
                      onTap: () async {
                        final file = await _pickDocument();
                        if (file != null) setState(() => _nonGstCertificate = file);
                      },
                      onRemove: () => setState(() => _nonGstCertificate = null),
                      uploadLabel: l10n.vendorUploadDocument,
                      uploadHint: l10n.vendorUploadDocumentHint,
                    ),
                    const SizedBox(height: 16),

                    // MSME Certificate
                    _buildFileUploadSection(
                      label: l10n.vendorMsmeCertificate,
                      subtitle: l10n.vendorMsmeCertificateSubtitle,
                      file: _msmeCertificate,
                      onTap: () async {
                        final file = await _pickDocument();
                        if (file != null) setState(() => _msmeCertificate = file);
                      },
                      onRemove: () => setState(() => _msmeCertificate = null),
                      uploadLabel: l10n.vendorUploadDocument,
                      uploadHint: l10n.vendorUploadDocumentHint,
                    ),
                    const SizedBox(height: 16),

                    // FSSAI Certificate
                    _buildFileUploadSection(
                      label: l10n.vendorFssaiCertificate,
                      subtitle: l10n.vendorFssaiCertificateSubtitle,
                      file: _fssaiCertificate,
                      onTap: () async {
                        final file = await _pickDocument();
                        if (file != null) setState(() => _fssaiCertificate = file);
                      },
                      onRemove: () => setState(() => _fssaiCertificate = null),
                      uploadLabel: l10n.vendorUploadDocument,
                      uploadHint: l10n.vendorUploadDocumentHint,
                    ),
                    const SizedBox(height: 16),

                    // Shop Agreement
                    _buildFileUploadSection(
                      label: l10n.vendorShopAgreement,
                      subtitle: l10n.vendorShopAgreementSubtitle,
                      file: _shopAgreement,
                      onTap: () async {
                        final file = await _pickDocument();
                        if (file != null) setState(() => _shopAgreement = file);
                      },
                      onRemove: () => setState(() => _shopAgreement = null),
                      uploadLabel: l10n.vendorUploadDocument,
                      uploadHint: l10n.vendorUploadDocumentHint,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Submit button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: HomeDesign.brandGreen
                          .withOpacity(0.6),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            l10n.vendorSubmitApplication,
                            style: HomeDesign.headerStrong.copyWith(
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══ BOTTOM SHEETS ══════════════════════════════════════════════════════════

  void _showAadharSheet(AppLocalizations l10n) {
    final numberCtrl = TextEditingController(text: _aadharNumber ?? '');
    XFile? docFile = _aadharDocument;
    final sheetFormKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: sheetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSheetHeader(
                  icon: Icons.badge_rounded,
                  title: l10n.vendorAadharDetails,
                ),
                const SizedBox(height: 20),
                _buildSheetTextField(
                  label: l10n.vendorAadharNumber,
                  hint: l10n.vendorAadharNumberHint,
                  controller: numberCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Aadhar number is required';
                    if (!RegExp(r'^\d{12}$').hasMatch(v.trim())) {
                      return 'Enter a valid 12-digit Aadhar number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.vendorAadharDocument,
                  style: HomeDesign.tileLabel.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                _buildSheetFileUpload(
                  file: docFile,
                  uploadLabel: l10n.vendorUploadDocument,
                  uploadHint: l10n.vendorUploadDocumentHint,
                  onTap: () async {
                    final f = await _pickDocument();
                    if (f != null) setSheet(() => docFile = f);
                  },
                  onRemove: () => setSheet(() => docFile = null),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (sheetFormKey.currentState?.validate() != true) return;
                      if (docFile == null) {
                        AppToastMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.vendorAadhaarFileRequired),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _aadharNumber = numberCtrl.text.trim();
                        _aadharDocument = docFile;
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.vendorSaveAndVerify,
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
        ),
      ),
    );
  }

  void _showPanSheet(AppLocalizations l10n) {
    final numberCtrl = TextEditingController(text: _panNumber ?? '');
    XFile? docFile = _panDocument;
    final sheetFormKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: sheetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSheetHeader(
                  icon: Icons.credit_card_rounded,
                  title: l10n.vendorPanDetails,
                ),
                const SizedBox(height: 20),
                _buildSheetTextField(
                  label: l10n.vendorPanCardNumber,
                  hint: l10n.vendorPanCardNumberHint,
                  controller: numberCtrl,
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'PAN number is required';
                    if (!RegExp(
                      r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$',
                    ).hasMatch(v.trim().toUpperCase())) {
                      return 'Enter a valid PAN card number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.vendorPanDocument,
                  style: HomeDesign.tileLabel.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                _buildSheetFileUpload(
                  file: docFile,
                  uploadLabel: l10n.vendorUploadDocument,
                  uploadHint: l10n.vendorUploadDocumentHint,
                  onTap: () async {
                    final f = await _pickDocument();
                    if (f != null) setSheet(() => docFile = f);
                  },
                  onRemove: () => setSheet(() => docFile = null),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (sheetFormKey.currentState?.validate() != true) return;
                      if (docFile == null) {
                        AppToastMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.vendorPanFileRequired),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _panNumber = numberCtrl.text.trim().toUpperCase();
                        _panDocument = docFile;
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.vendorSaveAndVerify,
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
        ),
      ),
    );
  }

  void _showBankSheet(AppLocalizations l10n) {
    final accountCtrl = TextEditingController(text: _bankAccountNumber ?? '');
    final ifscCtrl = TextEditingController(text: _bankIfscCode ?? '');
    final bankNameCtrl = TextEditingController(text: _bankName ?? '');
    XFile? docFile = _bankDocument;
    final sheetFormKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: sheetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSheetHeader(
                  icon: Icons.account_balance_rounded,
                  title: l10n.vendorBankDetails,
                ),
                const SizedBox(height: 20),
                _buildSheetTextField(
                  label: l10n.vendorAccountNumber,
                  hint: l10n.vendorAccountNumberHint,
                  controller: accountCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Account number is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildSheetTextField(
                  label: l10n.vendorIfscCode,
                  hint: l10n.vendorIfscCodeHint,
                  controller: ifscCtrl,
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'IFSC code is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildSheetTextField(
                  label: l10n.vendorBankName,
                  hint: l10n.vendorBankNameHint,
                  controller: bankNameCtrl,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Bank name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.vendorUploadBankProof,
                  style: HomeDesign.headerStrong.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.vendorUploadBankProofSubtitle,
                  style: HomeDesign.caption.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.vendorBankDocument,
                  style: HomeDesign.tileLabel.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                _buildSheetFileUpload(
                  file: docFile,
                  uploadLabel: l10n.vendorUploadDocument,
                  uploadHint: l10n.vendorUploadDocumentHint,
                  onTap: () async {
                    final f = await _pickDocument();
                    if (f != null) setSheet(() => docFile = f);
                  },
                  onRemove: () => setSheet(() => docFile = null),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (sheetFormKey.currentState?.validate() != true) return;
                      if (docFile == null) {
                        AppToastMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.vendorBankFileRequired),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _bankAccountNumber = accountCtrl.text.trim();
                        _bankIfscCode = ifscCtrl.text.trim().toUpperCase();
                        _bankName = bankNameCtrl.text.trim();
                        _bankDocument = docFile;
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.vendorSaveAndVerify,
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
        ),
      ),
    );
  }

  void _showGstSheet(AppLocalizations l10n) {
    final numberCtrl = TextEditingController(text: _gstNumber ?? '');
    XFile? docFile = _gstDocument;
    final sheetFormKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: sheetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSheetHeader(
                  icon: Icons.receipt_long_rounded,
                  title: l10n.vendorGstDetails,
                ),
                const SizedBox(height: 20),
                _buildSheetTextField(
                  label: l10n.vendorGstNumberLabel,
                  hint: l10n.vendorGstNumberHint,
                  controller: numberCtrl,
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'GST number is required';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.vendorGstDocument,
                  style: HomeDesign.tileLabel.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                _buildSheetFileUpload(
                  file: docFile,
                  uploadLabel: l10n.vendorUploadDocument,
                  uploadHint: l10n.vendorUploadDocumentHint,
                  onTap: () async {
                    final f = await _pickDocument();
                    if (f != null) setSheet(() => docFile = f);
                  },
                  onRemove: () => setSheet(() => docFile = null),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      if (sheetFormKey.currentState?.validate() != true) return;
                      if (docFile == null) {
                        AppToastMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.vendorGstFileRequired),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _gstNumber = numberCtrl.text.trim().toUpperCase();
                        _gstDocument = docFile;
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeDesign.brandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.vendorSaveAndVerify,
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
        ),
      ),
    );
  }

  // ══ WIDGET BUILDERS ════════════════════════════════════════════════════════

  static const Color _inputFill = Color(0xFFF9FBF9);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// White shadow card that groups one form section.
  Widget _formCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: HomeDesign.tileLabel.copyWith(fontSize: 13.5),
    );
  }

  OutlineInputBorder _inputBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: HomeDesign.tileRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildInfoCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF1FAF3), Color(0xFFEAF6EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.brandGreen.withOpacity(0.2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreen.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.storefront_rounded,
              color: HomeDesign.brandGreen,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.joinAsVendorTitle,
                  style: HomeDesign.headerStrong.copyWith(
                    fontSize: 18,
                    color: HomeDesign.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.vendorFillDetails,
                  style: HomeDesign.body.copyWith(
                    fontSize: 13,
                    color: HomeDesign.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    IconData icon = Icons.storefront_rounded,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: HomeDesign.brandGreen, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: HomeDesign.headerStrong),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: HomeDesign.caption.copyWith(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    IconData? icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool isRequired = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(isRequired ? '$label *' : label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction ?? TextInputAction.next,
          validator: validator,
          maxLines: maxLines,
          textCapitalization: textCapitalization,
          style: HomeDesign.body.copyWith(color: HomeDesign.ink, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13.5),
            prefixIcon: icon == null
                ? null
                : Icon(icon, color: HomeDesign.brandGreen, size: 20),
            filled: true,
            fillColor: _inputFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: _inputBorder(HomeDesign.searchBorder),
            enabledBorder: _inputBorder(HomeDesign.searchBorder),
            focusedBorder: _inputBorder(HomeDesign.brandGreen, 1.6),
            errorBorder: _inputBorder(AppColors.error),
            focusedErrorBorder: _inputBorder(AppColors.error, 1.6),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationRow({
    required String label,
    required Location? location,
    required VoidCallback onTap,
  }) {
    final hasLocation = location != null;
    final displayText = hasLocation
        ? (location.formattedAddress ??
              '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}')
        : AppLocalizations.of(context)!.vendorPickLocation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 8),
        Material(
          color: hasLocation ? HomeDesign.brandGreenSoft : _inputFill,
          borderRadius: HomeDesign.tileRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: HomeDesign.tileRadius,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                borderRadius: HomeDesign.tileRadius,
                border: Border.all(
                  color: hasLocation
                      ? HomeDesign.brandGreen.withOpacity(0.5)
                      : HomeDesign.searchBorder,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: hasLocation
                          ? Colors.white
                          : HomeDesign.brandGreenSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      color: HomeDesign.brandGreen,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      displayText,
                      style: hasLocation
                          ? HomeDesign.body.copyWith(
                              color: HomeDesign.ink,
                              fontSize: 13.5,
                            )
                          : HomeDesign.searchHint.copyWith(fontSize: 13.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: HomeDesign.inkMuted,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageSection({
    required String label,
    required String subtitle,
    required List<XFile> images,
    required int maxCount,
    required String addLabel,
    required VoidCallback onAdd,
    required void Function(int) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 2),
        Text(subtitle, style: HomeDesign.caption.copyWith(fontSize: 12)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            // Existing images
            ...images.asMap().entries.map((entry) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: HomeDesign.tileRadius,
                      border: Border.all(color: HomeDesign.line),
                      boxShadow: HomeDesign.softShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: HomeDesign.tileRadius,
                      child: Image.file(
                        File(entry.value.path),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -6,
                    right: -6,
                    child: GestureDetector(
                      onTap: () => onRemove(entry.key),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: HomeDesign.discountRed,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
            // Add button
            if (images.length < maxCount)
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft.withOpacity(0.6),
                    borderRadius: HomeDesign.tileRadius,
                    border: Border.all(
                      color: HomeDesign.brandGreen.withOpacity(0.35),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        color: HomeDesign.brandGreen,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        addLabel,
                        style: HomeDesign.tileLabel.copyWith(
                          fontSize: 10.5,
                          color: HomeDesign.brandGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDocumentRow({
    required IconData icon,
    required String title,
    required bool isSaved,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSaved ? HomeDesign.brandGreenSoft.withOpacity(0.55) : _inputFill,
      borderRadius: HomeDesign.tileRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: HomeDesign.tileRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: HomeDesign.tileRadius,
            border: Border.all(
              color: isSaved
                  ? HomeDesign.brandGreen.withOpacity(0.45)
                  : HomeDesign.searchBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSaved ? Colors.white : HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: HomeDesign.brandGreen, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: HomeDesign.productName.copyWith(fontSize: 14.5),
                ),
              ),
              if (isSaved)
                Icon(
                  Icons.check_circle_rounded,
                  color: HomeDesign.brandGreen,
                  size: 22,
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: HomeDesign.inkMuted,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileUploadSection({
    required String label,
    required String subtitle,
    required XFile? file,
    required VoidCallback onTap,
    required VoidCallback onRemove,
    required String uploadLabel,
    required String uploadHint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 2),
        Text(subtitle, style: HomeDesign.caption.copyWith(fontSize: 12)),
        const SizedBox(height: 8),
        _buildSheetFileUpload(
          file: file,
          uploadLabel: uploadLabel,
          uploadHint: uploadHint,
          onTap: onTap,
          onRemove: onRemove,
        ),
      ],
    );
  }

  // ── Sheet helpers ─────────────────────────────────────────────────────────

  Widget _buildSheetHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: HomeDesign.brandGreen, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: HomeDesign.headerStrong.copyWith(fontSize: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildSheetTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      validator: validator,
      textCapitalization: textCapitalization,
      style: HomeDesign.body.copyWith(color: HomeDesign.ink, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: HomeDesign.body.copyWith(fontSize: 13.5),
        floatingLabelStyle: HomeDesign.tileLabel.copyWith(
          fontSize: 13,
          color: HomeDesign.brandGreen,
        ),
        hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13.5),
        filled: true,
        fillColor: _inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: _inputBorder(HomeDesign.searchBorder),
        enabledBorder: _inputBorder(HomeDesign.searchBorder),
        focusedBorder: _inputBorder(HomeDesign.brandGreen, 1.6),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, 1.6),
      ),
    );
  }

  Widget _buildSheetFileUpload({
    required XFile? file,
    required String uploadLabel,
    required String uploadHint,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    if (file != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: HomeDesign.brandGreenSoft.withOpacity(0.7),
          borderRadius: HomeDesign.tileRadius,
          border: Border.all(color: HomeDesign.brandGreen.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: HomeDesign.brandGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                file.name,
                style: HomeDesign.productName.copyWith(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: HomeDesign.discountRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: HomeDesign.discountRed,
                  size: 17,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Material(
      color: _inputFill,
      borderRadius: HomeDesign.tileRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: HomeDesign.tileRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: HomeDesign.tileRadius,
            border: Border.all(
              color: HomeDesign.brandGreen.withOpacity(0.3),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_upload_rounded,
                  color: HomeDesign.brandGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      uploadLabel,
                      style: HomeDesign.tileLabel.copyWith(
                        fontSize: 13.5,
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      uploadHint,
                      style: HomeDesign.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
