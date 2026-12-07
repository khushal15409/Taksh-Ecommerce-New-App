import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

/// "Trending Products ........ View All >"
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;

  const HomeSectionHeader({super.key, required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(HomeDesign.pagePadding, 0, HomeDesign.pagePadding - 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: HomeDesign.sectionTitle),
          ),
          if (onViewAll != null)
            InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.homeViewAll, style: HomeDesign.viewAll),
                    const Icon(Icons.chevron_right_rounded, size: 20, color: HomeDesign.brandGreen),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
