import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';

/// Under a pincode field: once ALL six digits are entered (not on every keystroke) it asks the
/// server and shows, separately, whether Standard and Quick delivery are available there. It
/// only informs; it never blocks the form.
class PincodeAvailabilityHint extends StatefulWidget {
  final TextEditingController controller;

  const PincodeAvailabilityHint({super.key, required this.controller});

  @override
  State<PincodeAvailabilityHint> createState() => _PincodeAvailabilityHintState();
}

class _PincodeAvailabilityHintState extends State<PincodeAvailabilityHint> {
  PincodeStatus? _status;
  String? _checked; // the pincode the answer / request is for
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _onChanged();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    final v = widget.controller.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(v)) {
      if (_status != null || _loading || _error != null || _checked != null) {
        setState(() {
          _status = null;
          _error = null;
          _loading = false;
          _checked = null;
        });
      }
      return;
    }
    if (v == _checked) return;
    _check(v);
  }

  Future<void> _check(String pincode) async {
    setState(() {
      _checked = pincode;
      _loading = true;
      _error = null;
      _status = null;
    });
    try {
      final res = await GoLiveApi.shared.checkPincode(pincode);
      // The field changed while waiting: this answer is stale.
      if (!mounted || _checked != pincode) return;
      setState(() {
        _status = res;
        _loading = false;
      });
    } on GoLiveException catch (e) {
      if (!mounted || _checked != pincode) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 8),
            Text('Checking delivery…', style: TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(_error!, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      );
    }
    final s = _status;
    // An older backend has no such API: nothing to show.
    if (s == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line('Standard delivery', s.standard),
          const SizedBox(height: 4),
          _line('Quick delivery', s.quick),
        ],
      ),
    );
  }

  Widget _line(String title, GoLiveAnswer a) {
    final color = a.available ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(a.available ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '$title: ', style: const TextStyle(fontWeight: FontWeight.w700)),
              // the server's own message, in the language of the app
              TextSpan(text: a.message.isNotEmpty ? a.message : (a.available ? 'Available' : 'Not available')),
            ]),
            style: TextStyle(fontSize: 12, color: color, height: 1.25),
          ),
        ),
      ],
    );
  }
}
