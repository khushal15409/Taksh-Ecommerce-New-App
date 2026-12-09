import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/services/razorpay_service.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/app_spacing.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/courier_booking.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/courier_quote.dart';
import 'package:taksh_e_commerce/features/home_service/domain/entities/home_service.dart';
import 'package:taksh_e_commerce/features/home_service/domain/usecases/courier_usecases.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_cubit.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/cubit/home_service_state.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/pages/courier_history_page.dart';
import 'package:taksh_e_commerce/features/home_service/presentation/utils/service_form_validators.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

// Dashboard theme surfaces used across this page.
const _pageBg = Color(0xFFF4F7F4);
const _softFill = Color(0xFFF7FAF7);

/// White rounded shadow card of the dashboard theme.
const _cardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: HomeDesign.cardRadius,
  border: Border.fromBorderSide(BorderSide(color: HomeDesign.line)),
  boxShadow: [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ],
);

/// Courier booking form page with vibrant, responsive UI.
///
/// Flow (same as the other services): live courier rates for the two pincodes
/// → create the booking + Razorpay order → Razorpay checkout → verify payment.
class CourierBookingPage extends StatelessWidget {
  final HomeService service;

  const CourierBookingPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeServiceCubit>(),
      child: _CourierBookingForm(service: service),
    );
  }
}

class _CourierBookingForm extends StatefulWidget {
  final HomeService service;

  const _CourierBookingForm({required this.service});

  @override
  State<_CourierBookingForm> createState() => _CourierBookingFormState();
}

class _CourierBookingFormState extends State<_CourierBookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  // Field keys: used to validate single fields and scroll to the first error.
  final _nameKey = GlobalKey<FormFieldState<String>>();
  final _mobileKey = GlobalKey<FormFieldState<String>>();
  final _pickupAddressKey = GlobalKey<FormFieldState<String>>();
  final _pickupPincodeKey = GlobalKey<FormFieldState<String>>();
  final _deliveryNameKey = GlobalKey<FormFieldState<String>>();
  final _deliveryMobileKey = GlobalKey<FormFieldState<String>>();
  final _deliveryAddressKey = GlobalKey<FormFieldState<String>>();
  final _deliveryPincodeKey = GlobalKey<FormFieldState<String>>();
  final _productDetailsKey = GlobalKey<FormFieldState<String>>();
  final _packagingDetailsKey = GlobalKey<FormFieldState<String>>();
  final _weightKey = GlobalKey<FormFieldState<String>>();
  final _lengthKey = GlobalKey<FormFieldState<String>>();
  final _heightKey = GlobalKey<FormFieldState<String>>();
  final _widthKey = GlobalKey<FormFieldState<String>>();

  // Customer details
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();

  // Address
  final _pickupAddressController = TextEditingController();
  final _pickupPincodeController = TextEditingController();
  final _deliveryNameController = TextEditingController();
  final _deliveryMobileController = TextEditingController();
  final _deliveryAddressController = TextEditingController();
  final _deliveryPincodeController = TextEditingController();
  final _productDetailsController = TextEditingController();
  final _packagingDetailsController = TextEditingController();

  // Parcel
  final _weightController = TextEditingController(); // in grams
  final _lengthController = TextEditingController();
  final _heightController = TextEditingController();
  final _widthController = TextEditingController();
  final _notesController = TextEditingController();

  late final List<TextEditingController> _allControllers;

  String _dimensionUnit = 'cm';
  XFile? _productImage;

  /// Errors only start re-validating live after the first failed attempt, so
  /// a field's message disappears as soon as the user fixes it.
  AutovalidateMode _autoMode = AutovalidateMode.disabled;

  // Courier selection
  bool _showCouriers = false;
  String? _selectedCourierId;
  CourierQuote? _quote;
  bool _loadingQuote = false;
  String? _quoteError;
  String? _quoteSignature;

  // Payment
  late final RazorpayService _razorpayService;
  CourierBooking? _pendingBooking;
  String? _pendingSignature;
  PaymentSuccessResponse? _lastPayment;

  CourierQuoteOption? get _selectedCourier {
    final quote = _quote;
    if (quote == null) return null;
    for (final courier in quote.couriers) {
      if (courier.courierCompanyId == _selectedCourierId) return courier;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _allControllers = [
      _nameController,
      _mobileController,
      _pickupAddressController,
      _pickupPincodeController,
      _deliveryNameController,
      _deliveryMobileController,
      _deliveryAddressController,
      _deliveryPincodeController,
      _productDetailsController,
      _packagingDetailsController,
      _weightController,
      _lengthController,
      _heightController,
      _widthController,
      _notesController,
    ];
    for (final c in _allControllers) {
      c.addListener(_onFormChanged);
    }
    _razorpayService = RazorpayService();
    _razorpayService.initialize(
      onSuccess: _handleRazorpaySuccess,
      onFailure: _handleRazorpayFailure,
    );
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    for (final c in _allControllers) {
      c.removeListener(_onFormChanged);
      c.dispose();
    }
    super.dispose();
  }

  // ── Change tracking ──

  String _quoteSig() => [
    _pickupPincodeController.text.trim(),
    _deliveryPincodeController.text.trim(),
    _weightController.text.trim(),
    _lengthController.text.trim(),
    _heightController.text.trim(),
    _widthController.text.trim(),
    _dimensionUnit,
  ].join('|');

  String _fullSig() => [
    ..._allControllers.map((c) => c.text.trim()),
    _dimensionUnit,
    _selectedCourierId ?? '',
    _productImage?.path ?? '',
  ].join('|');

  /// Rates depend on pincodes / weight / size, and an unpaid booking must
  /// match what is on screen, so changing either drops the stale state.
  void _onFormChanged() {
    if (_quoteSignature != null && _quoteSig() != _quoteSignature) {
      setState(() {
        _quote = null;
        _selectedCourierId = null;
        _quoteSignature = null;
        _quoteError = null;
        _showCouriers = false;
        _pendingBooking = null;
        _pendingSignature = null;
        _lastPayment = null;
      });
      return;
    }
    if (_pendingBooking != null && _fullSig() != _pendingSignature) {
      _pendingBooking = null;
      _pendingSignature = null;
      _lastPayment = null;
    }
  }

  // ── Quote ──

  void _checkAndComparePrice() {
    final valid = validateFields([
      _pickupPincodeKey,
      _deliveryPincodeKey,
      _weightKey,
      _lengthKey,
      _heightKey,
      _widthKey,
    ]);
    if (!valid) {
      setState(() => _autoMode = AutovalidateMode.onUserInteraction);
      return;
    }
    FocusScope.of(context).unfocus();

    setState(() {
      _showCouriers = true;
      _selectedCourierId = null;
      _quote = null;
      _quoteError = null;
      _quoteSignature = _quoteSig();
      _pendingBooking = null;
      _pendingSignature = null;
      _lastPayment = null;
    });

    context.read<HomeServiceCubit>().fetchCourierQuote(
      GetCourierQuoteParams(
        pickupPincode: _pickupPincodeController.text.trim(),
        deliveryPincode: _deliveryPincodeController.text.trim(),
        weightGrams: double.parse(_weightController.text.trim()),
        dimensionLength: double.parse(_lengthController.text.trim()),
        dimensionHeight: double.parse(_heightController.text.trim()),
        dimensionWidth: double.parse(_widthController.text.trim()),
        dimensionUnit: _dimensionUnit,
      ),
    );
  }

  void _selectCourier(CourierQuoteOption courier) {
    setState(() => _selectedCourierId = courier.courierCompanyId);
  }

  // ── Booking + payment ──

  void _submit() {
    final courier = _selectedCourier;
    if (courier == null) return;

    final valid = validateFields([
      _nameKey,
      _mobileKey,
      _pickupAddressKey,
      _pickupPincodeKey,
      _deliveryNameKey,
      _deliveryMobileKey,
      _deliveryAddressKey,
      _deliveryPincodeKey,
      _productDetailsKey,
      _packagingDetailsKey,
      _weightKey,
      _lengthKey,
      _heightKey,
      _widthKey,
    ]);
    if (!valid) {
      setState(() => _autoMode = AutovalidateMode.onUserInteraction);
      return;
    }
    FocusScope.of(context).unfocus();

    final cubit = context.read<HomeServiceCubit>();

    // A booking was already created for exactly this form (e.g. the payment
    // was cancelled): pay for it instead of creating a duplicate.
    final pending = _pendingBooking;
    if (pending != null) {
      final payment = _lastPayment;
      if (payment != null) {
        _handleRazorpaySuccess(payment);
      } else if (pending.payment != null) {
        _openCheckout(pending, pending.payment!);
      } else {
        cubit.createCourierPayment(pending.bookingId);
      }
      return;
    }

    final notes = _notesController.text.trim();
    cubit.submitCourierBooking(
      CreateCourierBookingParams(
        customerName: _nameController.text.trim(),
        customerMobile: _mobileController.text.trim(),
        pickupAddress: _pickupAddressController.text.trim(),
        pickupPincode: _pickupPincodeController.text.trim(),
        deliveryName: _deliveryNameController.text.trim(),
        deliveryMobile: _deliveryMobileController.text.trim(),
        deliveryAddress: _deliveryAddressController.text.trim(),
        deliveryPincode: _deliveryPincodeController.text.trim(),
        productDetails: _productDetailsController.text.trim(),
        packagingDetails: _packagingDetailsController.text.trim(),
        weightGrams: double.parse(_weightController.text.trim()),
        dimensionLength: double.parse(_lengthController.text.trim()),
        dimensionHeight: double.parse(_heightController.text.trim()),
        dimensionWidth: double.parse(_widthController.text.trim()),
        dimensionUnit: _dimensionUnit,
        courierCompanyId: courier.courierCompanyId,
        quotedRate: courier.rate,
        customerNotes: notes.isNotEmpty ? notes : null,
        itemPhotoPath: _productImage?.path,
      ),
    );
  }

  void _openCheckout(CourierBooking booking, CourierPaymentOrder order) {
    _razorpayService.openCheckout(
      razorpayOrderId: order.razorpayOrderId,
      amountInPaise: order.amountInPaise,
      razorpayKey: order.razorpayKey,
      orderNumber: booking.bookingNumber,
      userName: _nameController.text.trim(),
      userPhone: _mobileController.text.trim(),
    );
  }

  void _handleBookingCreated(CourierBooking booking) {
    _pendingBooking = booking;
    _pendingSignature = _fullSig();
    _lastPayment = null;

    final order = booking.payment;
    if (order != null) {
      _openCheckout(booking, order);
    } else {
      // The gateway order was not created together with the booking.
      context.read<HomeServiceCubit>().createCourierPayment(booking.bookingId);
    }
  }

  void _handleRazorpaySuccess(PaymentSuccessResponse response) {
    if (!mounted) return;
    final booking = _pendingBooking;
    if (booking == null) return;

    _lastPayment = response;
    context.read<HomeServiceCubit>().verifyCourierPayment(
      VerifyCourierPaymentParams(
        bookingId: booking.bookingId,
        razorpayOrderId: response.orderId ?? '',
        razorpayPaymentId: response.paymentId ?? '',
        razorpaySignature: response.signature ?? '',
      ),
    );
  }

  void _handleRazorpayFailure(PaymentFailureResponse response) {
    if (!mounted) return;
    _showError(
      response.message ?? 'Payment could not be completed. Please try again.',
    );
  }

  void _showError(String message) {
    AppToastMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _onBookingError(String message) {
    _showError(message);
    // A changed price / unavailable courier needs fresh rates.
    if (message.toLowerCase().contains('quote')) {
      _checkAndComparePrice();
    }
  }

  void _onPaymentVerified(CourierPaymentResult result) {
    final booking = _pendingBooking;
    _pendingBooking = null;
    _pendingSignature = null;
    _lastPayment = null;
    _showSuccessDialog(
      bookingNumber: booking?.bookingNumber ?? '',
      courierName: result.courierName.isNotEmpty
          ? result.courierName
          : (booking?.courierName ?? ''),
      amount: result.amount > 0 ? result.amount : (booking?.totalAmount ?? 0),
      status: result.status,
      paymentStatus: result.paymentStatus,
      awbCode: result.awbCode,
    );
    _resetForm();
  }

  void _resetForm() {
    for (final c in _allControllers) {
      c.removeListener(_onFormChanged);
      c.clear();
      c.addListener(_onFormChanged);
    }
    setState(() {
      _dimensionUnit = 'cm';
      _productImage = null;
      _autoMode = AutovalidateMode.disabled;
      _showCouriers = false;
      _selectedCourierId = null;
      _quote = null;
      _quoteError = null;
      _quoteSignature = null;
    });
    _formKey.currentState?.reset();
  }

  String _formatAmount(double amount) {
    final roundedAmount = amount.truncateToDouble();
    if (amount == roundedAmount) {
      return amount.toStringAsFixed(0);
    }

    return amount.toStringAsFixed(2);
  }

  String _deliveryEstimate(CourierQuoteOption courier) {
    final days = courier.estimatedDeliveryDays;
    final parts = <String>[
      if (days != null) 'Delivery in $days ${days == 1 ? 'day' : 'days'}',
      if (courier.serviceType != null)
        courier.serviceType![0].toUpperCase() +
            courier.serviceType!.substring(1),
    ];
    return parts.isEmpty ? 'Standard delivery' : parts.join(' • ');
  }

  Widget _buildCourierSelector() {
    final quote = _quote;

    if (_loadingQuote) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _softFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HomeDesign.line),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: HomeDesign.brandGreen,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Fetching courier rates...',
                style: HomeDesign.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    }

    if (_quoteError != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: HomeDesign.discountRed.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: HomeDesign.discountRed.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Could not fetch courier rates',
              style: HomeDesign.headerStrong.copyWith(
                fontSize: 14.5,
                color: HomeDesign.discountRed,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(_quoteError!, style: HomeDesign.body),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: _checkAndComparePrice,
              style: OutlinedButton.styleFrom(
                foregroundColor: HomeDesign.brandGreen,
                side: const BorderSide(color: HomeDesign.brandGreen),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (quote == null || quote.couriers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _softFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: HomeDesign.line),
        ),
        child: Text(
          'No courier is available for these pincodes right now.',
          style: HomeDesign.body,
        ),
      );
    }

    final couriers = [...quote.couriers]
      ..sort((a, b) => a.totalAmount.compareTo(b.totalAmount));

    return Column(
      children: [
        for (final courier in couriers)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => _selectCourier(courier),
                borderRadius: BorderRadius.circular(14),
                child: Builder(
                  builder: (context) {
                    final selected =
                        _selectedCourierId == courier.courierCompanyId;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? HomeDesign.brandGreenSoft
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? HomeDesign.brandGreen
                              : HomeDesign.line,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? HomeDesign.brandGreen
                                    : HomeDesign.inkMuted,
                                width: 2,
                              ),
                              color: selected
                                  ? HomeDesign.brandGreen
                                  : Colors.transparent,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  courier.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: selected
                                        ? HomeDesign.brandGreenDark
                                        : HomeDesign.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _deliveryEstimate(courier),
                                  style: HomeDesign.caption.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '₹${_formatAmount(courier.totalAmount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: selected
                                  ? HomeDesign.brandGreen
                                  : HomeDesign.ink,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: HomeDesign.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Select Image Source', style: HomeDesign.headerStrong),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ImageSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: 'Camera',
                    color: HomeDesign.brandGreen,
                    onTap: () => Navigator.pop(ctx, ImageSource.camera),
                  ),
                  _ImageSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    color: HomeDesign.orange,
                    onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;
    final image = await _picker.pickImage(source: source, imageQuality: 80);
    if (image != null) {
      setState(() => _productImage = image);
      _onFormChanged();
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: HomeDesign.body.copyWith(fontSize: 13.5),
      floatingLabelStyle: const TextStyle(
        color: HomeDesign.brandGreen,
        fontWeight: FontWeight.w800,
      ),
      hintStyle: HomeDesign.searchHint.copyWith(fontSize: 13.5),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 20, color: HomeDesign.brandGreen)
          : null,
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
        borderSide: const BorderSide(
          color: HomeDesign.discountRed,
          width: 1.6,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _textField({
    required Key fieldKey,
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    int? maxLength,
    int maxLines = 1,
    bool digitsOnly = false,
    bool decimal = false,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      decoration: _inputDecoration(label: label, hint: hint, prefixIcon: icon),
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : keyboardType,
      textCapitalization: capitalization,
      maxLength: maxLength,
      maxLines: maxLines,
      inputFormatters: [
        if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
        if (decimal) FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        title: Text(
          widget.service.name,
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: HomeDesign.ink,
        iconTheme: const IconThemeData(color: HomeDesign.ink),
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CourierHistoryPage(serviceId: widget.service.id),
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: HomeDesign.brandGreen,
                backgroundColor: HomeDesign.brandGreenSoft,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('History'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _selectedCourier != null ? _buildPayBar() : null,
      body: BlocListener<HomeServiceCubit, HomeServiceState>(
        listener: (context, state) {
          if (state is HomeServiceCourierQuoteLoading) {
            setState(() {
              _loadingQuote = true;
              _quoteError = null;
            });
          } else if (state is HomeServiceCourierQuoteLoaded) {
            setState(() {
              _loadingQuote = false;
              _quoteError = null;
              _quote = state.quote;
              _selectedCourierId = null;
            });
          } else if (state is HomeServiceCourierQuoteError) {
            setState(() {
              _loadingQuote = false;
              _quoteError = state.message;
              _quote = null;
              _selectedCourierId = null;
            });
          } else if (state is HomeServiceCourierBookingSuccess) {
            _handleBookingCreated(state.booking);
          } else if (state is HomeServiceCourierBookingError) {
            _onBookingError(state.message);
          } else if (state is HomeServiceCourierPaymentOrderReady) {
            final booking = _pendingBooking;
            if (booking != null && booking.bookingId == state.bookingId) {
              _openCheckout(booking, state.order);
            }
          } else if (state is HomeServiceCourierPaymentError) {
            _showError(state.message);
          } else if (state is HomeServiceCourierPaymentVerified) {
            _onPaymentVerified(state.result);
          } else if (state is HomeServiceCourierPaymentVerificationError) {
            // The payment may already be captured: keep the response so the
            // button retries verification instead of charging again.
            _showError(state.message);
          }
        },
        child: Form(
          key: _formKey,
          autovalidateMode: _autoMode,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            children: [
              // ── Customer & Pickup Details ──
              _FormSection(
                title: l10n.customerAndPickupDetails,
                icon: Icons.assignment_ind_rounded,
                children: [
                  _textField(
                    fieldKey: _nameKey,
                    controller: _nameController,
                    label: 'Customer Name',
                    hint: 'Enter full name',
                    icon: Icons.person_outline_rounded,
                    capitalization: TextCapitalization.words,
                    validator: (v) =>
                        ServiceFormValidators.name(v, label: 'customer name'),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _mobileKey,
                    controller: _mobileController,
                    label: 'Mobile Number',
                    hint: '10-digit mobile number',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    digitsOnly: true,
                    validator: ServiceFormValidators.mobile,
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _pickupAddressKey,
                    controller: _pickupAddressController,
                    label: l10n.pickupAddress,
                    hint: l10n.enterPickupAddress,
                    icon: Icons.home_rounded,
                    maxLines: 2,
                    validator: (v) => ServiceFormValidators.address(
                      v,
                      label: 'pickup address',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _pickupPincodeKey,
                    controller: _pickupPincodeController,
                    label: l10n.pickupPincode,
                    hint: '6-digit pincode',
                    icon: Icons.pin_drop_rounded,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    digitsOnly: true,
                    validator: ServiceFormValidators.pincode,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Delivery Section ──
              _FormSection(
                title: l10n.deliveryDetails,
                icon: Icons.local_shipping_rounded,
                accent: HomeDesign.orange,
                children: [
                  _textField(
                    fieldKey: _deliveryNameKey,
                    controller: _deliveryNameController,
                    label: 'Delivery Contact Name',
                    hint: 'Enter receiver name',
                    icon: Icons.person_outline_rounded,
                    capitalization: TextCapitalization.words,
                    validator: (v) =>
                        ServiceFormValidators.name(v, label: 'receiver name'),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _deliveryMobileKey,
                    controller: _deliveryMobileController,
                    label: 'Delivery Mobile Number',
                    hint: '10-digit mobile number',
                    icon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    digitsOnly: true,
                    validator: ServiceFormValidators.mobile,
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _deliveryAddressKey,
                    controller: _deliveryAddressController,
                    label: 'Delivery Address',
                    hint: 'Enter full delivery address',
                    icon: Icons.flag_rounded,
                    maxLines: 2,
                    validator: (v) => ServiceFormValidators.address(
                      v,
                      label: 'delivery address',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _deliveryPincodeKey,
                    controller: _deliveryPincodeController,
                    label: 'Delivery Pincode',
                    hint: '6-digit pincode',
                    icon: Icons.pin_drop_rounded,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    digitsOnly: true,
                    validator: ServiceFormValidators.pincode,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Product Details ──
              _FormSection(
                title: l10n.productDetails,
                icon: Icons.inventory_rounded,
                children: [
                  _textField(
                    fieldKey: _productDetailsKey,
                    controller: _productDetailsController,
                    label: l10n.productDetails,
                    hint: l10n.enterProductDetails,
                    icon: Icons.description_rounded,
                    maxLines: 2,
                    capitalization: TextCapitalization.sentences,
                    validator: (v) => ServiceFormValidators.requiredText(
                      v,
                      'Please enter product details',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _textField(
                    fieldKey: _packagingDetailsKey,
                    controller: _packagingDetailsController,
                    label: l10n.packagingDetails,
                    hint: l10n.enterPackagingDetails,
                    icon: Icons.inventory_2_rounded,
                    capitalization: TextCapitalization.sentences,
                    validator: (v) => ServiceFormValidators.requiredText(
                      v,
                      'Please enter packaging details',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Parcel Details ──
              _FormSection(
                title: l10n.parcelDetails,
                icon: Icons.inventory_2_rounded,
                children: [
                  _textField(
                    fieldKey: _weightKey,
                    controller: _weightController,
                    label: 'Weight (grams)',
                    hint: 'e.g. 500',
                    icon: Icons.scale_rounded,
                    decimal: true,
                    validator: (v) =>
                        ServiceFormValidators.positiveNumber(v, 'weight'),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),

                  // Dimension unit toggle
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _softFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: HomeDesign.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: HomeDesign.brandGreenSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.straighten_rounded,
                            size: 16,
                            color: HomeDesign.brandGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Dimensions:',
                          style: HomeDesign.productName.copyWith(fontSize: 13.5),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Row(
                            children: [
                              _UnitChip(
                                label: 'cm',
                                selected: _dimensionUnit == 'cm',
                                onTap: () {
                                  setState(() => _dimensionUnit = 'cm');
                                  _onFormChanged();
                                },
                              ),
                              const SizedBox(width: 8),
                              _UnitChip(
                                label: 'inch',
                                selected: _dimensionUnit == 'inch',
                                onTap: () {
                                  setState(() => _dimensionUnit = 'inch');
                                  _onFormChanged();
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),

                  // L × H × W
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _textField(
                          fieldKey: _lengthKey,
                          controller: _lengthController,
                          label: 'L ($_dimensionUnit)',
                          hint: 'Length',
                          decimal: true,
                          validator: (v) =>
                              ServiceFormValidators.positiveNumber(v, 'length'),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 4, right: 4, top: 12),
                        child: Text(
                          '×',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: HomeDesign.inkMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _textField(
                          fieldKey: _heightKey,
                          controller: _heightController,
                          label: 'H ($_dimensionUnit)',
                          hint: 'Height',
                          decimal: true,
                          validator: (v) =>
                              ServiceFormValidators.positiveNumber(v, 'height'),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 4, right: 4, top: 12),
                        child: Text(
                          '×',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: HomeDesign.inkMuted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _textField(
                          fieldKey: _widthKey,
                          controller: _widthController,
                          label: 'W ($_dimensionUnit)',
                          hint: 'Width',
                          decimal: true,
                          validator: (v) =>
                              ServiceFormValidators.positiveNumber(v, 'width'),
                        ),
                      ),
                    ],
                  ),

                  // ── Volumetric info hint ──
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: HomeDesign.orange.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 14,
                          color: HomeDesign.orangeDark,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _dimensionUnit == 'inch'
                                ? 'Inches will be converted to cm for volumetric calculation'
                                : 'Volumetric weight = (L×W×H) / 5000 kg → grams',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: HomeDesign.orangeDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Additional Info ──
              _FormSection(
                title: l10n.additionalInfo,
                icon: Icons.note_alt_rounded,
                children: [
                  TextFormField(
                    controller: _notesController,
                    decoration: _inputDecoration(
                      label: 'Customer Notes (optional)',
                      hint: 'e.g. Handle with care',
                      prefixIcon: Icons.notes_rounded,
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),
                  _ImagePickerCard(
                    image: _productImage,
                    onTap: _pickImage,
                    onRemove: () {
                      setState(() => _productImage = null);
                      _onFormChanged();
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Check and Compare Price Button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _loadingQuote ? null : _checkAndComparePrice,
                  icon: const Icon(Icons.compare_arrows_rounded, size: 22),
                  label: const Text(
                    'Compare Delivery Partners',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeDesign.orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: HomeDesign.orange.withValues(
                      alpha: 0.5,
                    ),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              // ── Weight Comparison (shown after check) ──
              if (_showCouriers) ...[
                const SizedBox(height: 12),
                _buildWeightComparison(),
                if (_quote != null) const SizedBox(height: 12),

                // ── Delivery Partners ──
                _FormSection(
                  title: 'Select Delivery Partner',
                  icon: Icons.local_shipping_rounded,
                  children: [_buildCourierSelector()],
                ),

                const SizedBox(height: 12),

                // ── Price summary (the pay button sits in the sticky bar) ──
                if (_selectedCourier != null) ...[
                  _buildPriceSummary(_selectedCourier!),
                ],
              ],

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Sticky bottom bar holding the Book & Pay button.
  Widget _buildPayBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: BlocBuilder<HomeServiceCubit, HomeServiceState>(
            builder: (context, state) {
              final loading =
                  state is HomeServiceCourierBookingSubmitting ||
                  state is HomeServiceCourierPaymentVerifying;
              final retry = _pendingBooking != null;
              final amount = _formatAmount(
                _pendingBooking?.totalAmount ?? _selectedCourier!.totalAmount,
              );
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : _submit,
                  icon: loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.payment_rounded, size: 22),
                  label: Text(
                    loading
                        ? 'Processing...'
                        : (retry
                              ? 'Retry Payment • ₹$amount'
                              : 'Book & Pay • ₹$amount'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: HomeDesign.brandGreen.withValues(
                      alpha: 0.6,
                    ),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPriceSummary(CourierQuoteOption courier) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        children: [
          _BookingInfoRow(label: 'Courier', value: courier.name),
          const SizedBox(height: AppSpacing.xs),
          _BookingInfoRow(
            label: 'Courier charge',
            value: '₹${_formatAmount(courier.rate)}',
          ),
          const SizedBox(height: AppSpacing.xs),
          _BookingInfoRow(
            label: 'Service charge',
            value: '₹${_formatAmount(courier.serviceCharge)}',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: _BookingInfoRow(
              label: 'Total payable',
              value: '₹${_formatAmount(courier.totalAmount)}',
              highlightValue: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightComparison() {
    final quote = _quote;
    if (quote == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.analytics_rounded,
                  size: 17,
                  color: HomeDesign.brandGreen,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Weight Details',
                style: HomeDesign.headerStrong.copyWith(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _WeightRow(
            label: 'Actual Weight',
            value: '${_formatAmount(quote.actualWeightGrams)} g',
            isHigher: false,
          ),
          const SizedBox(height: 8),
          _WeightRow(
            label: 'Chargeable Weight',
            value: '${_formatAmount(quote.weightKg)} kg',
            isHigher: true,
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog({
    required String bookingNumber,
    required String courierName,
    required double amount,
    required String status,
    required String paymentStatus,
    String? awbCode,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Success icon ──
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: HomeDesign.brandGreen.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: HomeDesign.brandGreen.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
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
                'Courier Booking Confirmed',
                style: HomeDesign.headerStrong.copyWith(fontSize: 19),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Booking $bookingNumber is paid and confirmed.',
                style: HomeDesign.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Booking summary card ──
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: _softFill,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: HomeDesign.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BookingInfoRow(
                      label: 'Booking Number',
                      value: bookingNumber,
                    ),
                    if (courierName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _BookingInfoRow(
                        label: 'Delivery Partner',
                        value: courierName,
                      ),
                    ],
                    if (awbCode != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _BookingInfoRow(label: 'AWB', value: awbCode),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    _BookingInfoRow(
                      label: 'Amount Paid',
                      value: '₹${_formatAmount(amount)}',
                      highlightValue: true,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _StatusChip(
                          label: status.toUpperCase(),
                          backgroundColor: const Color(0xFFFFF8E1),
                          textColor: const Color(0xFFF57F17),
                        ),
                        _StatusChip(
                          label: 'PAYMENT ${paymentStatus.toUpperCase()}',
                          backgroundColor: HomeDesign.brandGreenSoft,
                          textColor: HomeDesign.brandGreen,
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
                        foregroundColor: HomeDesign.inkSoft,
                        textStyle: const TextStyle(fontWeight: FontWeight.w700),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: HomeDesign.line),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: HomeDesign.brandGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CourierHistoryPage(
                                serviceId: widget.service.id,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          elevation: 0,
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

// ─── Form Section Card ─────────────────────────────────────────────────────
/// White shadow card with a tinted-circle icon header.
class _FormSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final List<Widget> children;

  const _FormSection({
    required this.title,
    required this.icon,
    this.accent = HomeDesign.brandGreen,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Section header ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent == HomeDesign.brandGreen
                        ? HomeDesign.brandGreenSoft
                        : accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accent, size: 18),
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
          // ── Form fields ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ─── Unit Chip ─────────────────────────────────────────────────────────────
class _UnitChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UnitChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? HomeDesign.brandGreenSoft : Colors.white,
          borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
          border: Border.all(
            color: selected ? HomeDesign.brandGreen : HomeDesign.searchBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? HomeDesign.brandGreen : HomeDesign.inkSoft,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ─── Image Picker Card ─────────────────────────────────────────────────────
class _ImagePickerCard extends StatelessWidget {
  final XFile? image;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _ImagePickerCard({
    this.image,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (image != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Image.file(
              File(image!.path),
              width: double.infinity,
              height: 180,
              fit: BoxFit.cover,
            ),
            // Gradient overlay at top-right for remove button
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Colors.black45, Colors.transparent],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(14),
                  ),
                ),
                padding: const EdgeInsets.only(
                  left: 16,
                  bottom: 16,
                  top: 6,
                  right: 6,
                ),
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: HomeDesign.discountRed,
                    ),
                  ),
                ),
              ),
            ),
            // "Change" label
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.6),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Tap to change image',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            // Tap to change
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(
            color: HomeDesign.searchBorder,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(14),
          color: _softFill,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 22,
                color: HomeDesign.brandGreen,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Add Item Photo (optional)',
              style: HomeDesign.body.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Image Source Option (for bottom sheet) ─────────────────────────────────
class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ImageSourceOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: HomeDesign.ink,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlightValue;

  const _BookingInfoRow({
    required this.label,
    required this.value,
    this.highlightValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: highlightValue
                ? HomeDesign.productName.copyWith(fontSize: 14)
                : HomeDesign.body.copyWith(fontSize: 13),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: highlightValue ? HomeDesign.brandGreen : HomeDesign.ink,
              fontSize: highlightValue ? 17 : 14,
              fontWeight: highlightValue ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _StatusChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
          color: textColor,
        ),
      ),
    );
  }
}

// ─── Weight Row ────────────────────────────────────────────────────────────
class _WeightRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHigher;

  const _WeightRow({
    required this.label,
    required this.value,
    required this.isHigher,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: HomeDesign.body.copyWith(fontSize: 13)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isHigher ? HomeDesign.brandGreenSoft : _softFill,
            borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            border: isHigher ? null : Border.all(color: HomeDesign.line),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontWeight: isHigher ? FontWeight.w800 : FontWeight.w600,
              fontSize: 13,
              color: isHigher ? HomeDesign.brandGreen : HomeDesign.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}
