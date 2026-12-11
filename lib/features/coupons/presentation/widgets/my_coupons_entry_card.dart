import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/features/coupons/data/my_coupons_api.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/my_coupons_page.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// Profile card that opens My Coupons: a ticket-shaped strip with how many
/// coupons are ready to use. When the count can't be loaded it simply shows
/// no number.
class MyCouponsEntryCard extends StatefulWidget {
  const MyCouponsEntryCard({super.key});

  @override
  State<MyCouponsEntryCard> createState() => _MyCouponsEntryCardState();
}

class _MyCouponsEntryCardState extends State<MyCouponsEntryCard> {
  int? _active;

  @override
  void initState() {
    super.initState();
    _loadCount();
  }

  Future<void> _loadCount() async {
    try {
      final r = await MyCouponsApi().fetch();
      if (mounted) setState(() => _active = r.activeCount);
    } catch (_) {
      // No number on the card; the page itself shows the error and Retry.
    }
  }

  Future<void> _open() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MyCouponsPage()),
    );
    // A coupon may have been used meanwhile.
    if (mounted) _loadCount();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = _active;
    return Semantics(
      button: true,
      label: l10n.myCouponsTitle,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _open,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF4E5), Color(0xFFFFE3C2)],
              ),
              border: Border.all(color: const Color(0xFFFFD3A1)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF47B20).withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFA24C), Color(0xFFF47B20)],
                      ),
                    ),
                    child: const Icon(Icons.confirmation_number_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.myCouponsTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HomeDesign.ink,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.couponsEntrySubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF9A5A1C),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (active != null && active > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF47B20),
                        borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                      ),
                      child: Text(
                        l10n.myCouponsActiveCount('$active'),
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFF9A5A1C)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
