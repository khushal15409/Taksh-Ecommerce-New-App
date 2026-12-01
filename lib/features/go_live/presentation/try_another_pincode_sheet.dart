import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';

/// "Try another pincode": the pincodes this product / shop is available at (paged), plus a
/// box to type any six-digit pincode. Pops with the chosen pincode, or null when closed.
///
/// Exactly one of [productId] / [vendorId] is given. The sheet only chooses a pincode; the
/// caller checks availability for it again.
class TryAnotherPincodeSheet extends StatefulWidget {
  final int? productId;
  final int? vendorId;
  final String deliveryType; // for a shop: normal | 1_day | 30_min

  const TryAnotherPincodeSheet({
    super.key,
    this.productId,
    this.vendorId,
    this.deliveryType = 'normal',
  }) : assert((productId == null) != (vendorId == null),
            'Give a product id or a shop id');

  static Future<String?> show(
    BuildContext context, {
    int? productId,
    int? vendorId,
    String deliveryType = 'normal',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => TryAnotherPincodeSheet(
        productId: productId,
        vendorId: vendorId,
        deliveryType: deliveryType,
      ),
    );
  }

  @override
  State<TryAnotherPincodeSheet> createState() => _TryAnotherPincodeSheetState();
}

class _TryAnotherPincodeSheetState extends State<TryAnotherPincodeSheet> {
  final _api = GoLiveApi.shared;
  final _controller = TextEditingController();
  final List<GoLivePincode> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _enforced = false;
  bool _hasMore = false;
  int _page = 0;
  String? _error;
  String? _inputError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<GoLivePincodePage> _fetch(int page) {
    return widget.productId != null
        ? _api.productPincodes(widget.productId!, page: page)
        : _api.vendorPincodes(widget.vendorId!,
            page: page, deliveryType: widget.deliveryType);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _fetch(1);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(res.pincodes);
        _enforced = res.goLiveEnforced;
        _hasMore = res.hasMore;
        _page = res.currentPage;
        _loading = false;
      });
    } on GoLiveException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _more() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final res = await _fetch(_page + 1);
      if (!mounted) return;
      setState(() {
        _items.addAll(res.pincodes);
        _hasMore = res.hasMore;
        _page = res.currentPage;
        _loadingMore = false;
      });
    } on GoLiveException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loadingMore = false;
      });
    }
  }

  void _submitTyped() {
    final v = _controller.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(v)) {
      setState(() => _inputError = 'Enter a valid 6-digit pincode');
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 14),
            const Center(
              child: Text('Try another pincode',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Enter 6-digit pincode',
                        errorText: _inputError,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        isDense: true,
                      ),
                      onChanged: (_) {
                        if (_inputError != null) setState(() => _inputError = null);
                      },
                      onSubmitted: (_) => _submitTyped(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(onPressed: _submitTyped, child: const Text('Check')),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Available at',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            Flexible(child: _list()),
          ],
        ),
      ),
    );
  }

  Widget _list() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Text(
          // Empty while the Go Live rule is not on: there is nothing to pick from, any pincode may be typed.
          _enforced
              ? 'No pincode is open for this yet. Please check back later.'
              : 'Type your pincode above to check.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      itemCount: _items.length + (_hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        if (i >= _items.length) {
          return TextButton(
            onPressed: _loadingMore ? null : _more,
            child: _loadingMore
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Load more'),
          );
        }
        final p = _items[i];
        return ListTile(
          dense: true,
          title: Text(p.pincode,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          // the area can be missing
          subtitle: p.area == null ? null : Text(p.area!),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).pop(p.pincode),
        );
      },
    );
  }
}
