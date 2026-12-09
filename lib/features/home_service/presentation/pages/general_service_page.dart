import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/services/razorpay_service.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/app_spacing.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/home_service.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/service_booking_payment.dart';
import 'package:taksh_e_commerce/features/home_service/domain/usecases/book_service.dart';
import 'package:taksh_e_commerce/features/home_service/domain/usecases/verify_service_booking.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_cubit.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_state.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/pages/service_history_page.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/utils/service_form_validators.dart';
import 'package:uuid/uuid.dart';

/// Booking form for general home services (Electrician, Plumber, Salon)
/// with vibrant, wallet-inspired UI.
///
/// The booking flow mirrors the product checkout: create the booking +
/// Razorpay order via `POST /service/book`, open the Razorpay checkout, then
/// verify the signature via `POST /service/book/verify`.
class GeneralServicePage extends StatelessWidget {
  final HomeService service;

  const GeneralServicePage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeServiceCubit>(),
      child: _GeneralServiceForm(service: service),
    );
  }
}

// ─── Per-service visual theming ────────────────────────────────────────────
class _ServiceTheme {
  final IconData icon;
  final List<Color> gradient;
  final Color bgLight;
  final Color borderColor;

  const _ServiceTheme({
    required this.icon,
    required this.gradient,
    required this.bgLight,
    required this.borderColor,
  });
}

const _serviceThemes = <String, _ServiceTheme>{
  'electrician': _ServiceTheme(
    icon: Icons.electrical_services_rounded,
    gradient: [Color(0xFF1976D2), Color(0xFF42A5F5)],
    bgLight: Color(0xFFE8F4FD),
    borderColor: Color(0xFFB3D9F7),
  ),
  'plumber': _ServiceTheme(
    icon: Icons.plumbing_rounded,
    gradient: [Color(0xFF2F7A4B), Color(0xFF66BB6A)],
    bgLight: Color(0xFFE8F5E9),
    borderColor: Color(0xFFB9DFB9),
  ),
  'salon-parlor': _ServiceTheme(
    icon: Icons.content_cut_rounded,
    gradient: [Color(0xFFC2185B), Color(0xFFEC407A)],
    bgLight: Color(0xFFFCE4EC),
    borderColor: Color(0xFFF8BBD0),
  ),
};

const _defaultTheme = _ServiceTheme(
  icon: Icons.home_repair_service_rounded,
  gradient: [Color(0xFFF97316), Color(0xFFF97316)],
  bgLight: Color(0xFFFFF3ED),
  borderColor: Color(0xFFFFD4BC),
);

class _GeneralServiceForm extends StatefulWidget {
  final HomeService service;

  const _GeneralServiceForm({required this.service});

  @override
  State<_GeneralServiceForm> createState() => _GeneralServiceFormState();
}

class _GeneralServiceFormState extends State<_GeneralServiceForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameKey = GlobalKey<FormFieldState<String>>();
  final _mobileKey = GlobalKey<FormFieldState<String>>();
  final _addressKey = GlobalKey<FormFieldState<String>>();
  final _cityKey = GlobalKey<FormFieldState<String>>();
  final _stateKey = GlobalKey<FormFieldState<String>>();
  final _pincodeKey = GlobalKey<FormFieldState<String>>();
  final _descriptionKey = GlobalKey<FormFieldState<String>>();

  /// Messages re-validate live (and clear while typing) only after the first
  /// failed submit.
  AutovalidateMode _autoMode = AutovalidateMode.disabled;

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  late final _ServiceTheme _theme;
  late final RazorpayService _razorpayService;

  /// Stable key for the current booking attempt so retries after a failed
  /// payment reuse the same booking instead of creating duplicates.
  String? _idempotencyKey;

  @override
  void initState() {
    super.initState();
    _theme = _serviceThemes[widget.service.slug] ?? _defaultTheme;
    _razorpayService = RazorpayService();
    _razorpayService.initialize(
      onSuccess: _handleRazorpaySuccess,
      onFailure: _handleRazorpayFailure,
    );
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = validateFields([
      _nameKey,
      _mobileKey,
      _addressKey,
      _cityKey,
      _stateKey,
      _pincodeKey,
      _descriptionKey,
    ]);
    if (!valid) {
      setState(() => _autoMode = AutovalidateMode.onUserInteraction);
      return;
    }

    _idempotencyKey ??= const Uuid().v4();

    final params = BookServiceParams(
      serviceId: widget.service.id,
      name: _nameController.text.trim(),
      mobile: _mobileController.text.trim(),
      addressLine1: _addressController.text.trim(),
      landmark: _landmarkController.text.trim().isNotEmpty
          ? _landmarkController.text.trim()
          : null,
      pincode: _pincodeController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      type: 'home',
      idempotencyKey: _idempotencyKey!,
      customerNotes: _buildCustomerNotes(),
    );

    FocusScope.of(context).unfocus();
    context.read<HomeServiceCubit>().bookService(params);
  }

  /// The API only accepts `customer_notes`, so the required service
  /// description and the optional notes are merged into a single field.
  String? _buildCustomerNotes() {
    final description = _descriptionController.text.trim();
    final notes = _notesController.text.trim();

    final parts = <String>[];
    if (description.isNotEmpty) parts.add(description);
    if (notes.isNotEmpty) parts.add('Additional notes: $notes');

    if (parts.isEmpty) return null;
    return parts.join('\n\n');
  }

  /// Handle the booking response: launch Razorpay, or show success directly
  /// when the service has no payable amount.
  void _handleBookingCreated(ServiceBookingPayment payment) {
    if (!payment.isPayable) {
      _idempotencyKey = null;
      _showSuccessDialog(
        bookingNumber: payment.booking.bookingNumber,
        status: payment.booking.status,
        paymentStatus: payment.booking.paymentStatus,
      );
      return;
    }

    _razorpayService.openCheckout(
      razorpayOrderId: payment.razorpayOrderId,
      amountInPaise: payment.amountInPaise,
      razorpayKey: payment.razorpayKey,
      orderNumber: payment.booking.bookingNumber,
      userName: _nameController.text.trim(),
      userPhone: _mobileController.text.trim(),
    );
  }

  void _handleRazorpaySuccess(PaymentSuccessResponse response) {
    if (!mounted) return;

    context.read<HomeServiceCubit>().verifyServiceBooking(
      VerifyServiceBookingParams(
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      ),
    );
  }

  void _handleRazorpayFailure(PaymentFailureResponse response) {
    if (!mounted) return;

    _showErrorSnackBar(
      response.message ?? 'Payment could not be completed. Please try again.',
    );
  }

  void _showErrorSnackBar(String message) {
    AppToastMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toStringAsFixed(0);
    }
    return amount.toStringAsFixed(2);
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: HomeDesign.body.copyWith(color: HomeDesign.inkMuted),
      floatingLabelStyle: HomeDesign.body.copyWith(
        color: HomeDesign.brandGreen,
        fontWeight: FontWeight.w800,
      ),
      hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13.5),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 20, color: HomeDesign.brandGreen)
          : null,
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: Colors.white,
      counterText: '',
      errorMaxLines: 2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HomeDesign.searchBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: HomeDesign.searchBorder),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final payableCharge = widget.service.serviceCharge;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: HomeDesign.ink),
        title: Text(
          widget.service.name,
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: HomeDesign.line),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ServiceHistoryPage(serviceId: widget.service.id),
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: HomeDesign.brandGreen,
                backgroundColor: HomeDesign.brandGreenSoft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('History'),
            ),
          ),
        ],
      ),
      body: BlocListener<HomeServiceCubit, HomeServiceState>(
        listener: (context, state) {
          if (state is HomeServiceBookingCreated) {
            _handleBookingCreated(state.payment);
          } else if (state is HomeServiceBookingConfirmed) {
            _idempotencyKey = null;
            _showSuccessDialog(
              bookingNumber: state.booking.bookingNumber,
              status: state.booking.status,
              paymentStatus: state.booking.paymentStatus,
            );
          } else if (state is HomeServiceBookingError) {
            // The booking itself failed (e.g. service unavailable), so the
            // next attempt is a fresh intent — drop the idempotency key.
            _idempotencyKey = null;
            _showErrorSnackBar(state.message);
          } else if (state is HomeServiceBookingVerificationError) {
            _showErrorSnackBar(state.message);
          }
        },
        child: Form(
          key: _formKey,
          autovalidateMode: _autoMode,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            children: [
              // ── Service summary ──
              _ServiceHeaderCard(service: widget.service, theme: _theme),

              const SizedBox(height: 12),

              // ── Customer Details Section ──
              _FormSection(
                title: 'Customer Details',
                icon: Icons.person_rounded,
                children: [
                  TextFormField(
                    key: _nameKey,
                    controller: _nameController,
                    decoration: _inputDecoration(
                      label: 'Customer Name',
                      hint: 'Enter your full name',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        ServiceFormValidators.name(v, label: 'customer name'),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  TextFormField(
                    key: _mobileKey,
                    controller: _mobileController,
                    decoration: _inputDecoration(
                      label: 'Mobile Number',
                      hint: '10-digit mobile number',
                      prefixIcon: Icons.phone_rounded,
                    ),
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: ServiceFormValidators.mobile,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Address Section ──
              _FormSection(
                title: 'Your Address',
                icon: Icons.location_on_rounded,
                children: [
                  TextFormField(
                    key: _addressKey,
                    controller: _addressController,
                    decoration: _inputDecoration(
                      label: 'Full Address',
                      hint: 'House / flat, street, area',
                      prefixIcon: Icons.home_rounded,
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    validator: (v) =>
                        ServiceFormValidators.address(v, label: 'address'),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  TextFormField(
                    controller: _landmarkController,
                    decoration: _inputDecoration(
                      label: 'Landmark (Optional)',
                      hint: 'Nearby landmark',
                      prefixIcon: Icons.place_rounded,
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: _cityKey,
                          controller: _cityController,
                          decoration: _inputDecoration(
                            label: 'City',
                            hint: 'City',
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: (v) => ServiceFormValidators.requiredText(
                            v,
                            'Please enter city',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextFormField(
                          key: _stateKey,
                          controller: _stateController,
                          decoration: _inputDecoration(
                            label: 'State',
                            hint: 'State',
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: (v) => ServiceFormValidators.requiredText(
                            v,
                            'Please enter state',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  TextFormField(
                    key: _pincodeKey,
                    controller: _pincodeController,
                    decoration: _inputDecoration(
                      label: 'Pincode',
                      hint: '6-digit pincode',
                      prefixIcon: Icons.pin_drop_rounded,
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: ServiceFormValidators.pincode,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Service Description Section ──
              _FormSection(
                title: 'Service Description',
                icon: Icons.description_rounded,
                children: [
                  TextFormField(
                    key: _descriptionKey,
                    controller: _descriptionController,
                    decoration: _inputDecoration(
                      label: 'Describe the service you need',
                      hint: 'e.g. Need to fix a leaking pipe in the kitchen',
                      prefixIcon: Icons.notes_rounded,
                      alignLabelWithHint: true,
                    ),
                    maxLines: 4,
                    validator: (v) => ServiceFormValidators.requiredText(
                      v,
                      'Please describe the service you need',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  TextFormField(
                    controller: _notesController,
                    decoration: _inputDecoration(
                      label: 'Additional Notes (Optional)',
                      hint: 'Any extra instructions for the service provider',
                      prefixIcon: Icons.sticky_note_2_rounded,
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Submit Button ──
              BlocBuilder<HomeServiceCubit, HomeServiceState>(
                builder: (context, state) {
                  final loading =
                      state is HomeServiceBookingCreating ||
                      state is HomeServiceBookingVerifying;
                  final label = payableCharge > 0
                      ? 'Book Service • ₹${_formatAmount(payableCharge)}'
                      : 'Book Service';

                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeDesign.brandGreen,
                        disabledBackgroundColor: HomeDesign.brandGreen
                            .withValues(alpha: 0.7),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog({
    required String bookingNumber,
    required String status,
    required String paymentStatus,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Success icon ──
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: Color(0x330E7A32), width: 1.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1F0E7A32),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: HomeDesign.brandGreen,
                  size: 36,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Booking Confirmed',
                style: HomeDesign.headerStrong.copyWith(fontSize: 19),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Your ${widget.service.name} service has been booked.',
                style: HomeDesign.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Booking summary card ──
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F7F4),
                  borderRadius: HomeDesign.cardRadius,
                  border: Border.all(color: HomeDesign.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Number',
                      style: HomeDesign.caption.copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bookingNumber,
                      style: HomeDesign.headerStrong.copyWith(
                        fontSize: 22,
                        color: HomeDesign.brandGreen,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Text(
                          'Status',
                          style: HomeDesign.caption.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4E0),
                            borderRadius: BorderRadius.circular(
                              HomeDesign.radiusPill,
                            ),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Text(
                          'Payment',
                          style: HomeDesign.caption.copyWith(fontSize: 12.5),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: HomeDesign.brandGreenSoft,
                            borderRadius: BorderRadius.circular(
                              HomeDesign.radiusPill,
                            ),
                          ),
                          child: Text(
                            paymentStatus.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: HomeDesign.brandGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Action buttons ──
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: HomeDesign.brandGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: HomeDesign.brandGreen),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ServiceHistoryPage(
                                serviceId: widget.service.id,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HomeDesign.brandGreen,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'View History',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Service summary card ──────────────────────────────────────────────────
class _ServiceHeaderCard extends StatelessWidget {
  final HomeService service;
  final _ServiceTheme theme;

  const _ServiceHeaderCard({required this.service, required this.theme});

  @override
  Widget build(BuildContext context) {
    final description = service.displayDescription;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: HomeDesign.servicesTile,
        ),
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.searchBorder),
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
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: HomeDesign.tileRadius,
              border: Border.all(color: theme.borderColor),
            ),
            child: Icon(theme.icon, color: theme.gradient.first, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeDesign.headerStrong.copyWith(
                    fontSize: 17,
                    color: HomeDesign.heroInk,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HomeDesign.heroBody,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Form Section Card ─────────────────────────────────────────────────────
class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Section header: green icon in a soft circle + bold title ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: HomeDesign.brandGreen, size: 17),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: HomeDesign.headerStrong.copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: HomeDesign.line),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
