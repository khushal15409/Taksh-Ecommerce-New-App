import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/delivery/delivery_context.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';
import 'package:taksh_e_commerce/features/go_live/presentation/try_another_pincode_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:taksh_e_commerce/core/widgets/app_dialog.dart';

/// Enforces the Go Live answer on the actions that matter (Add to cart, Buy now, Checkout).
/// The Go Live API only REPORTS availability; nothing stops an action unless the app does.
///
/// Returns true only when the action may go on:
///  - the server says `available`, or
///  - the server has no Go Live API yet (older backend; its old rules still apply there).
/// An unavailable verdict, or a check that could not be made (no internet, server error), stops
/// the action: a failed check is never read as "available".
class GoLiveGuard {
  GoLiveGuard._();

  static final GoLiveApi _api = GoLiveApi.shared;

  /// Check one PRODUCT (by product id) or, when only a variant id is known, that variant, for the
  /// customer's address / pincode before it is added to the cart or bought.
  static Future<bool> ensureCanBuy(
    BuildContext context, {
    int? productId,
    int? variantId,
  }) async {
    assert(productId != null || variantId != null);

    // Place first: a pincode or a selected address. Without one, ask for it.
    if (!DeliveryContext.instance.hasLocation) {
      final picked = await _askForLocation(context);
      // The tapped card may be rebuilt by the new location; the check below
      // needs no context, so the customer's tap still goes on (one tap).
      if (picked == null) return false;
    }

    // A pincode change by "Try another pincode" re-checks; loop until the customer gives up.
    while (true) {
      final GoLiveAnswer answer;
      try {
        answer = await _check(productId: productId, variantId: variantId);
      } on GoLiveException catch (e) {
        if (context.mounted) {
          AppToast.error(context, 'Could not check availability', message: e.message);
        }
        return false;
      }
      if (answer.available) return true;
      if (!context.mounted) return false;

      final retry = await _showUnavailable(
        context,
        answer: answer,
        productId: productId,
        variantId: variantId,
      );
      if (!retry || !context.mounted) return false;
      // The customer picked another pincode: it is in DeliveryContext now. Check again.
    }
  }

  /// Asks the Go Live answer for a product ahead of time (the product page does it when it
  /// opens), so the first "Add to cart" / "Buy now" tap gets the cached answer at once.
  /// Silent: nothing is shown, nothing is blocked, errors are ignored.
  static void prefetch({required int productId}) {
    if (!DeliveryContext.instance.hasLocation) return;
    _check(productId: productId).then((_) {}, onError: (_) {});
  }

  static final Set<int> _warmQueue = <int>{};
  static bool _warmScheduled = false;

  /// A listed card with an "Add" button asks for its product's answer in the background.
  /// The cards built together (one screen of a list) are asked in ONE request, and the
  /// answers are cached, so the "+" tap no longer waits for a Go Live request. Silent:
  /// nothing is shown or blocked, errors are ignored, the tap still checks as before.
  static void warm(int productId) {
    if (productId <= 0 || !DeliveryContext.instance.hasLocation) return;
    _warmQueue.add(productId);
    if (_warmScheduled) return;
    _warmScheduled = true;
    scheduleMicrotask(_flushWarm);
  }

  static void _flushWarm() {
    _warmScheduled = false;
    final ids = _warmQueue.toList();
    _warmQueue.clear();
    if (ids.isEmpty) return;
    try {
      final ctx = DeliveryContext.instance;
      if (!ctx.hasLocation) return;
      final pincode = ctx.pincode;
      final addressId = (pincode == null) ? ctx.serverAddressId : null;
      // Same place as [_check] asks for, so the tap finds these answers.
      _api.warmProducts(ids, pincode: pincode, addressId: addressId).then(
            (_) {},
            onError: (_) {},
          );
    } catch (_) {
      // Best effort only.
    }
  }

  static Future<GoLiveAnswer> _check({int? productId, int? variantId}) async {
    final ctx = DeliveryContext.instance;
    final pincode = ctx.pincode;
    // A typed / picked pincode is used as is; otherwise the selected address (needs sign-in).
    final addressId = (pincode == null) ? ctx.serverAddressId : null;

    if (productId != null) {
      return _api.checkProduct(productId, pincode: pincode, addressId: addressId);
    }
    final lines = await _api.checkProducts(
      variantIds: [variantId!],
      pincode: pincode,
      addressId: addressId,
    );
    if (lines.notDeployed) return const GoLiveAnswer.notDeployed();
    final line = lines.forVariant(variantId);
    // The variant was asked for but not answered: not a "yes".
    return line ??
        const GoLiveAnswer(
          available: false,
          code: 'product_unavailable',
          message: 'This product is not available right now.',
          goLiveEnforced: true,
        );
  }

  /// Dialog with the server's message. "Try another pincode" returns true after a new pincode
  /// was chosen (the caller checks again); everything else returns false.
  static Future<bool> _showUnavailable(
    BuildContext context, {
    required GoLiveAnswer answer,
    int? productId,
    int? variantId,
  }) async {
    final canChangePincode = answer.isLocationProblem && productId != null;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AppAlertDialog(
        tone: AppDialogTone.warning,
        iconData: Icons.location_off_rounded,
        title: const Text('Not available here'),
        content: Text(answer.message.isNotEmpty
            ? answer.message
            : 'This product is not available for your location.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('close'),
            child: const Text('Close'),
          ),
          if (answer.isLocationProblem)
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop('another'),
              child: const Text('Try another pincode'),
            ),
        ],
      ),
    );
    if (action != 'another' || !context.mounted) return false;

    String? pincode;
    if (canChangePincode) {
      pincode = await TryAnotherPincodeSheet.show(context, productId: productId);
    } else {
      pincode = await _typePincode(context);
    }
    if (pincode == null) return false;
    DeliveryContext.instance.overridePincode(pincode);
    return true;
  }

  /// No saved pincode / address yet: ask for a pincode (or go and choose an address).
  static Future<String?> _askForLocation(BuildContext context) async {
    final pincode = await _typePincode(
      context,
      title: 'Where should we deliver?',
      withAddressButton: true,
    );
    if (pincode == null) return null;
    DeliveryContext.instance.overridePincode(pincode);
    return pincode;
  }

  static Future<String?> _typePincode(
    BuildContext context, {
    String title = 'Enter your pincode',
    bool withAddressButton = false,
  }) {
    final controller = TextEditingController();
    String? error;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AppAlertDialog(
          iconData: Icons.pin_drop_rounded,
          centerContent: false,
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofocus: true,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '6-digit pincode',
                  errorText: error,
                ),
              ),
              if (withAddressButton)
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push(AppRoutes.addresses);
                  },
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  label: const Text('Choose a saved address'),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final v = controller.text.trim();
                if (!RegExp(r'^\d{6}$').hasMatch(v)) {
                  setState(() => error = 'Enter a valid 6-digit pincode');
                  return;
                }
                Navigator.of(ctx).pop(v);
              },
              child: const Text('Check'),
            ),
          ],
        ),
      ),
    );
  }
}
