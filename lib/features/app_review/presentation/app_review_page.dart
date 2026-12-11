import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/app_review/data/app_review_api.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Profile -> Rate & Review Taksh.
///
/// A user can rate the app once. If they already did, their review is shown
/// read-only with a thank-you note.
class AppReviewPage extends StatefulWidget {
  const AppReviewPage({super.key});

  @override
  State<AppReviewPage> createState() => _AppReviewPageState();
}

class _AppReviewPageState extends State<AppReviewPage> {
  final _api = AppReviewApi();
  final _reviewController = TextEditingController();

  bool _loading = true;
  bool _loadFailed = false;
  bool _submitting = false;
  int _rating = 0;
  AppReview? _existing;

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const Color _starColor = Color(0xFFFFB400);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final mine = await _api.mine();
      if (!mounted) return;
      setState(() {
        _existing = mine;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    if (_rating < 1) {
      AppErrorToast.show(context, message: l10n.appReviewSelectRating);
      return;
    }
    setState(() => _submitting = true);
    try {
      final saved = await _api.submit(
        rating: _rating,
        review: _reviewController.text,
      );
      if (!mounted) return;
      setState(() {
        _existing = saved;
        _submitting = false;
      });
    } on AppReviewAlreadySubmitted {
      if (!mounted) return;
      setState(() => _submitting = false);
      await _load(); // show what they submitted earlier
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppErrorToast.show(context);
    }
  }

  String _ratingLabel(AppLocalizations l10n, int rating) {
    switch (rating) {
      case 1:
        return l10n.appReviewRating1;
      case 2:
        return l10n.appReviewRating2;
      case 3:
        return l10n.appReviewRating3;
      case 4:
        return l10n.appReviewRating4;
      case 5:
        return l10n.appReviewRating5;
      default:
        return l10n.appReviewTapToRate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: AppBar(
        title: Text(
          l10n.rateReviewTaksh,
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
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_loading) {
      return Center(
        child: CircularProgressIndicator(color: HomeDesign.brandGreen),
      );
    }
    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppErrorToast.genericMessage,
                textAlign: TextAlign.center,
                style: HomeDesign.body,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _load,
                child: Text(AppLocalizations.of(context)!.retry),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 20),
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
        child: _existing != null
            ? _buildSubmitted(l10n, _existing!)
            : _buildForm(l10n),
      ),
    );
  }

  Widget _header(String title, String subtitle, IconData icon) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: HomeDesign.brandGreen, size: 38),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: HomeDesign.headerStrong.copyWith(fontSize: 19),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: HomeDesign.body.copyWith(height: 1.4, color: HomeDesign.heroInk),
        ),
      ],
    );
  }

  Widget _stars({required int value, ValueChanged<int>? onTap, double size = 42}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final star = i + 1;
        final icon = Icon(
          star <= value ? Icons.star_rounded : Icons.star_border_rounded,
          color: star <= value ? _starColor : const Color(0xFFC7CCD1),
          size: size,
        );
        if (onTap == null) {
          return Padding(padding: const EdgeInsets.all(2), child: icon);
        }
        return IconButton(
          onPressed: () => onTap(star),
          padding: const EdgeInsets.all(2),
          constraints: const BoxConstraints(),
          tooltip: '$star',
          icon: AnimatedScale(
            scale: star == value ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: icon,
          ),
        );
      }),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(l10n.appReviewHeading, l10n.appReviewSubheading, Icons.favorite_rounded),
        const SizedBox(height: 22),
        _stars(
          value: _rating,
          onTap: _submitting ? null : (v) => setState(() => _rating = v),
        ),
        const SizedBox(height: 8),
        Text(
          _ratingLabel(l10n, _rating),
          textAlign: TextAlign.center,
          style: HomeDesign.viewAll.copyWith(
            fontSize: 14,
            color: _rating > 0 ? HomeDesign.brandGreen : HomeDesign.ink.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _reviewController,
          enabled: !_submitting,
          maxLines: 5,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          style: HomeDesign.productName.copyWith(fontSize: 14.5),
          decoration: InputDecoration(
            hintText: l10n.appReviewHint,
            hintStyle: HomeDesign.searchHint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: HomeDesign.searchBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: HomeDesign.brandGreen, width: 1.6),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.appReviewOnceNote,
          style: HomeDesign.caption.copyWith(fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _submitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: HomeDesign.brandGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor: HomeDesign.brandGreen.withOpacity(0.6),
              disabledForegroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    l10n.appReviewSubmit,
                    style: HomeDesign.headerStrong.copyWith(fontSize: 15, color: Colors.white),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitted(AppLocalizations l10n, AppReview review) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(l10n.appReviewThanksTitle, l10n.appReviewThanksBody, Icons.verified_rounded),
        const SizedBox(height: 20),
        _stars(value: review.rating, size: 34),
        const SizedBox(height: 6),
        Text(
          _ratingLabel(l10n, review.rating),
          textAlign: TextAlign.center,
          style: HomeDesign.viewAll.copyWith(fontSize: 14),
        ),
        if (review.review != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: HomeDesign.line),
            ),
            child: Text(
              '“${review.review!}”',
              style: HomeDesign.body.copyWith(height: 1.45, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ],
    );
  }
}
