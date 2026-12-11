import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/constants/legal_constants.dart';

/// Privacy Policy page - displays app privacy policy and data handling practices
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.privacyPolicy,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero with last updated
            _buildHero(
              icon: Icons.privacy_tip_rounded,
              title: AppLocalizations.of(context)!.privacyPolicy,
              lastUpdated: AppLocalizations.of(context)!
                  .lastUpdated(LegalConstants.policiesLastUpdated),
            ),

            // Introduction
            _buildSection(
              context,
              icon: Icons.info_outline_rounded,
              title: AppLocalizations.of(context)!.privacyIntroTitle,
              content: AppLocalizations.of(context)!.privacyIntroContent,
              children: [
                _buildNote(
                  icon: Icons.info_outline_rounded,
                  color: AppColors.primaryOrange,
                  text: AppLocalizations.of(context)!.privacyAgreeContent,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.folder_shared_outlined,
              title: AppLocalizations.of(context)!.privacyCollectTitle,
              content: AppLocalizations.of(context)!.privacyCollectContent,
              children: [
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyPersonalTitle,
                  content: AppLocalizations.of(context)!.privacyPersonalContent,
                ),
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyUsageTitle,
                  content: AppLocalizations.of(context)!.privacyUsageContent,
                ),
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyTransactionTitle,
                  content:
                      AppLocalizations.of(context)!.privacyTransactionContent,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.tune_rounded,
              title: AppLocalizations.of(context)!.privacyUseTitle,
              content: AppLocalizations.of(context)!.privacyUseContent,
              children: [
                _buildListItems(
                  context,
                  [
                    AppLocalizations.of(context)!.privacyUseItem1,
                    AppLocalizations.of(context)!.privacyUseItem2,
                    AppLocalizations.of(context)!.privacyUseItem3,
                    AppLocalizations.of(context)!.privacyUseItem4,
                    AppLocalizations.of(context)!.privacyUseItem5,
                    AppLocalizations.of(context)!.privacyUseItem6,
                    AppLocalizations.of(context)!.privacyUseItem7,
                    AppLocalizations.of(context)!.privacyUseItem8,
                    AppLocalizations.of(context)!.privacyUseItem9,
                  ],
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.share_outlined,
              title: AppLocalizations.of(context)!.privacySharingTitle,
              content: AppLocalizations.of(context)!.privacySharingContent,
              children: [
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyProvidersTitle,
                  content:
                      AppLocalizations.of(context)!.privacyProvidersContent,
                ),
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyPartnersTitle,
                  content: AppLocalizations.of(context)!.privacyPartnersContent,
                ),
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyLegalTitle,
                  content: AppLocalizations.of(context)!.privacyLegalContent,
                ),
                _buildSubSection(
                  context,
                  title: AppLocalizations.of(context)!.privacyTransferTitle,
                  content: AppLocalizations.of(context)!.privacyTransferContent,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.lock_outline_rounded,
              title: AppLocalizations.of(context)!.privacySecurityTitle,
              content: AppLocalizations.of(context)!.privacySecurityContent,
              children: [
                _buildNote(
                  icon: Icons.security_rounded,
                  color: AppColors.warning,
                  text: AppLocalizations.of(context)!.privacySecurityNote,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.verified_user_outlined,
              title: AppLocalizations.of(context)!.privacyRightsTitle,
              content: AppLocalizations.of(context)!.privacyRightsContent,
              children: [
                _buildListItems(
                  context,
                  [
                    AppLocalizations.of(context)!.privacyRightsItem1,
                    AppLocalizations.of(context)!.privacyRightsItem2,
                    AppLocalizations.of(context)!.privacyRightsItem3,
                    AppLocalizations.of(context)!.privacyRightsItem4,
                    AppLocalizations.of(context)!.privacyRightsItem5,
                    AppLocalizations.of(context)!.privacyRightsItem6,
                    AppLocalizations.of(context)!.privacyRightsItem7,
                  ],
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.cookie_outlined,
              title: AppLocalizations.of(context)!.privacyCookiesTitle,
              content: AppLocalizations.of(context)!.privacyCookiesContent,
            ),

            _buildSection(
              context,
              icon: Icons.link_rounded,
              title: AppLocalizations.of(context)!.privacyLinksTitle,
              content: AppLocalizations.of(context)!.privacyLinksContent,
            ),

            _buildSection(
              context,
              icon: Icons.child_care_rounded,
              title: AppLocalizations.of(context)!.privacyChildrenTitle,
              content: AppLocalizations.of(context)!.privacyChildrenContent,
            ),

            _buildSection(
              context,
              icon: Icons.history_rounded,
              title: AppLocalizations.of(context)!.privacyRetentionTitle,
              content: AppLocalizations.of(context)!.privacyRetentionContent,
            ),

            _buildSection(
              context,
              icon: Icons.public_rounded,
              title: AppLocalizations.of(context)!.privacyInternationalTitle,
              content: AppLocalizations.of(context)!.privacyInternationalContent,
            ),

            _buildSection(
              context,
              icon: Icons.update_rounded,
              title: AppLocalizations.of(context)!.privacyChangesTitle,
              content: AppLocalizations.of(context)!.privacyChangesContent,
            ),

            _buildSection(
              context,
              icon: Icons.support_agent_rounded,
              title: AppLocalizations.of(context)!.privacyContactTitle,
              content: AppLocalizations.of(context)!.privacyContactContent,
            ),

            // Commitment
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [HomeDesign.brandGreenSoft, Color(0xFFF6FCF3)],
                ),
                borderRadius: HomeDesign.cardRadius,
                border: Border.all(color: HomeDesign.searchBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: HomeDesign.softShadow,
                    ),
                    child: Icon(
                      Icons.shield_rounded,
                      color: HomeDesign.brandGreen,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.privacyMattersTitle,
                          style: HomeDesign.headerStrong.copyWith(
                            fontSize: 15,
                            color: HomeDesign.heroInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!.privacyMattersContent,
                          style: HomeDesign.body.copyWith(
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  /// Small green-soft hero: icon in a white circle, title, last updated.
  Widget _buildHero({
    required IconData icon,
    required String title,
    required String lastUpdated,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [HomeDesign.brandGreenSoft, Color(0xFFF6FCF3)],
        ),
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.searchBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: HomeDesign.softShadow,
            ),
            child: Icon(icon, color: HomeDesign.brandGreen, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: HomeDesign.headerStrong.copyWith(
                    fontSize: 18,
                    color: HomeDesign.heroInk,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.update_rounded,
                      size: 14,
                      color: HomeDesign.brandGreen,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        lastUpdated,
                        style: HomeDesign.caption.copyWith(
                          color: HomeDesign.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A tinted callout inside a section card.
  Widget _buildNote({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: HomeDesign.body.copyWith(fontSize: 13, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String content,
    IconData icon = Icons.article_outlined,
    List<Widget> children = const [],
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 17, color: HomeDesign.brandGreen),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: HomeDesign.headerStrong.copyWith(
                    fontSize: 15,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            SupportContacts.applyTo(content),
            style: HomeDesign.body.copyWith(height: 1.5),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSubSection(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: HomeDesign.searchBorder, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: HomeDesign.productName.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            SupportContacts.applyTo(content),
            style: HomeDesign.body.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildListItems(BuildContext context, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 7),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: HomeDesign.body.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
