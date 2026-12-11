import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/constants/legal_constants.dart';

/// Terms & Conditions page - displays app terms and conditions
class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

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
          AppLocalizations.of(context)!.termsAndConditions,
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
              icon: Icons.description_rounded,
              title: AppLocalizations.of(context)!.termsAndConditions,
              lastUpdated: AppLocalizations.of(context)!
                  .lastUpdated(LegalConstants.policiesLastUpdated),
            ),

            // Introduction
            _buildSection(
              context,
              icon: Icons.info_outline_rounded,
              title: AppLocalizations.of(context)!.termsIntroTitle,
              content: AppLocalizations.of(context)!.termsIntroContent,
            ),

            _buildSection(
              context,
              icon: Icons.person_outline_rounded,
              title: AppLocalizations.of(context)!.termsAccountTitle,
              content: AppLocalizations.of(context)!.termsAccountContent,
            ),

            _buildSection(
              context,
              icon: Icons.fact_check_outlined,
              title: AppLocalizations.of(context)!.termsUserRespTitle,
              content: AppLocalizations.of(context)!.termsUserRespContent,
            ),

            _buildSection(
              context,
              icon: Icons.inventory_2_outlined,
              title: AppLocalizations.of(context)!.termsProductsTitle,
              content: AppLocalizations.of(context)!.termsProductsContent,
            ),

            _buildSection(
              context,
              icon: Icons.receipt_long_outlined,
              title: AppLocalizations.of(context)!.termsOrdersTitle,
              content: AppLocalizations.of(context)!.termsOrdersContent,
            ),

            _buildSection(
              context,
              icon: Icons.payments_outlined,
              title: AppLocalizations.of(context)!.termsPaymentTitle,
              content: AppLocalizations.of(context)!.termsPaymentContent,
            ),

            _buildSection(
              context,
              icon: Icons.local_shipping_outlined,
              title: AppLocalizations.of(context)!.termsShippingTitle,
              content: AppLocalizations.of(context)!.termsShippingContent,
            ),

            _buildSection(
              context,
              icon: Icons.cancel_outlined,
              title: AppLocalizations.of(context)!.termsCancelTitle,
              content: AppLocalizations.of(context)!.termsCancelContent,
            ),

            _buildSection(
              context,
              icon: Icons.assignment_return_outlined,
              title: AppLocalizations.of(context)!.termsReturnsTitle,
              content: AppLocalizations.of(context)!.termsReturnsContent,
            ),

            _buildSection(
              context,
              icon: Icons.local_offer_outlined,
              title: AppLocalizations.of(context)!.termsOffersTitle,
              content: AppLocalizations.of(context)!.termsOffersContent,
            ),

            _buildSection(
              context,
              icon: Icons.copyright_rounded,
              title: AppLocalizations.of(context)!.termsIpTitle,
              content: AppLocalizations.of(context)!.termsIpContent,
            ),

            _buildSection(
              context,
              icon: Icons.privacy_tip_outlined,
              title: AppLocalizations.of(context)!.termsPrivacyTitle,
              content: AppLocalizations.of(context)!.termsPrivacyContent,
            ),

            _buildSection(
              context,
              icon: Icons.balance_rounded,
              title: AppLocalizations.of(context)!.termsLiabilityTitle,
              content: AppLocalizations.of(context)!.termsLiabilityContent,
            ),

            _buildSection(
              context,
              icon: Icons.shield_outlined,
              title: AppLocalizations.of(context)!.termsIndemnifyTitle,
              content: AppLocalizations.of(context)!.termsIndemnifyContent,
            ),

            _buildSection(
              context,
              icon: Icons.edit_note_rounded,
              title: AppLocalizations.of(context)!.termsModTitle,
              content: AppLocalizations.of(context)!.termsModContent,
            ),

            _buildSection(
              context,
              icon: Icons.block_rounded,
              title: AppLocalizations.of(context)!.termsTerminationTitle,
              content: AppLocalizations.of(context)!.termsTerminationContent,
            ),

            _buildSection(
              context,
              icon: Icons.gavel_rounded,
              title: AppLocalizations.of(context)!.termsLawTitle,
              content: AppLocalizations.of(context)!.termsLawContent,
            ),

            _buildSection(
              context,
              icon: Icons.report_outlined,
              title: AppLocalizations.of(context)!.termsGrievanceTitle,
              content: AppLocalizations.of(context)!.termsGrievanceContent,
            ),

            _buildSection(
              context,
              icon: Icons.support_agent_rounded,
              title: AppLocalizations.of(context)!.termsContactTitle,
              content: AppLocalizations.of(context)!.termsContactContent,
            ),

            // Acceptance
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
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: HomeDesign.softShadow,
                    ),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      color: HomeDesign.brandGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.termsAck,
                      style: HomeDesign.body.copyWith(
                        fontSize: 13,
                        height: 1.45,
                        color: HomeDesign.heroInk,
                      ),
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

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String content,
    IconData icon = Icons.article_outlined,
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
        ],
      ),
    );
  }
}
