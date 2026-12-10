import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';

/// About Us page - displays company information and mission
class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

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
          AppLocalizations.of(context)!.aboutUs,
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
            // Hero Section
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [HomeDesign.brandGreenSoft, Color(0xFFF6FCF3)],
                ),
                borderRadius: HomeDesign.cardRadius,
                border: Border.all(color: HomeDesign.searchBorder),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: HomeDesign.cardShadow,
                    ),
                    child: Icon(
                      Icons.shopping_bag_rounded,
                      size: 38,
                      color: HomeDesign.brandGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Taksh E-Commerce', // Brand name usually remains same or localized separately if needed
                    textAlign: TextAlign.center,
                    style: HomeDesign.headerStrong.copyWith(
                      fontSize: 22,
                      color: HomeDesign.heroInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Shopping, delivered to your door',
                    textAlign: TextAlign.center,
                    style: HomeDesign.body.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),

            // Our Story
            _buildSection(
              context,
              icon: Icons.auto_stories_rounded,
              title: AppLocalizations.of(context)!.ourStory,
              content: AppLocalizations.of(context)!.ourStoryContent,
            ),

            _buildSection(
              context,
              icon: Icons.flag_rounded,
              title: AppLocalizations.of(context)!.ourMission,
              content: AppLocalizations.of(context)!.ourMissionContent,
            ),

            _buildSection(
              context,
              icon: Icons.visibility_rounded,
              title: AppLocalizations.of(context)!.ourVision,
              content: AppLocalizations.of(context)!.ourVisionContent,
            ),

            // Core Values
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    Icons.favorite_rounded,
                    AppLocalizations.of(context)!.ourCoreValues,
                  ),
                  const SizedBox(height: 6),
                  _buildValueCard(
                    context,
                    icon: Icons.verified_user_rounded,
                    title: AppLocalizations.of(context)!.trustTransparency,
                    description:
                        AppLocalizations.of(context)!.trustTransparencyDesc,
                    color: AppColors.primaryOrange,
                  ),
                  _buildValueCard(
                    context,
                    icon: Icons.stars_rounded,
                    title: AppLocalizations.of(context)!.qualityFirst,
                    description: AppLocalizations.of(context)!.qualityFirstDesc,
                    color: HomeDesign.brandGreen,
                  ),
                  _buildValueCard(
                    context,
                    icon: Icons.people_rounded,
                    title: AppLocalizations.of(context)!.customerCentricity,
                    description:
                        AppLocalizations.of(context)!.customerCentricityDesc,
                    color: AppColors.info,
                  ),
                  _buildValueCard(
                    context,
                    icon: Icons.storefront_rounded,
                    title: AppLocalizations.of(context)!.sustainability,
                    description:
                        AppLocalizations.of(context)!.sustainabilityDesc,
                    color: HomeDesign.brandGreen,
                  ),
                  _buildValueCard(
                    context,
                    icon: Icons.rocket_launch_rounded,
                    title: AppLocalizations.of(context)!.innovation,
                    description: AppLocalizations.of(context)!.innovationDesc,
                    color: AppColors.primaryOrange,
                    showDivider: false,
                  ),
                ],
              ),
            ),

            // What We Offer
            _buildSection(
              context,
              icon: Icons.local_mall_rounded,
              title: AppLocalizations.of(context)!.whatWeOffer,
              content: AppLocalizations.of(context)!.whatWeOfferContent,
            ),

            // Statistics
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    Icons.insights_rounded,
                    AppLocalizations.of(context)!.ourImpact,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildHighlight(
                          context,
                          Icons.bolt_rounded,
                          AppLocalizations.of(context)!.aboutHighlightExpress,
                        ),
                      ),
                      Expanded(
                        child: _buildHighlight(
                          context,
                          Icons.local_shipping_rounded,
                          AppLocalizations.of(context)!.aboutHighlightDelivery,
                        ),
                      ),
                      Expanded(
                        child: _buildHighlight(
                          context,
                          Icons.lock_outline_rounded,
                          AppLocalizations.of(context)!.aboutHighlightPayments,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildHighlight(
                          context,
                          Icons.payments_rounded,
                          AppLocalizations.of(context)!.aboutHighlightCod,
                        ),
                      ),
                      Expanded(
                        child: _buildHighlight(
                          context,
                          Icons.assignment_return_rounded,
                          AppLocalizations.of(context)!.aboutHighlightReturns,
                        ),
                      ),
                      Expanded(
                        child: _buildHighlight(
                          context,
                          Icons.storefront_rounded,
                          AppLocalizations.of(context)!.aboutHighlightLocal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Contact Section
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    Icons.support_agent_rounded,
                    AppLocalizations.of(context)!.getInTouch,
                  ),
                  const SizedBox(height: 14),
                  ValueListenableBuilder<int>(
                    valueListenable: SupportContacts.changes,
                    builder: (context, _, __) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildContactItem(
                          context,
                          Icons.email_rounded,
                          AppLocalizations.of(context)!.emailLabel,
                          SupportContacts.email,
                        ),
                        if (SupportContacts.phone.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildContactItem(
                            context,
                            Icons.phone_rounded,
                            'Phone',
                            SupportContacts.phone,
                          ),
                        ],
                        const SizedBox(height: 12),
                        _buildContactItem(
                          context,
                          Icons.location_on_rounded,
                          AppLocalizations.of(context)!.addressLabel,
                          SupportContacts.address,
                        ),
                        if (SupportContacts.hours.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildContactItem(
                            context,
                            Icons.access_time_rounded,
                            'Support hours',
                            SupportContacts.hours,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Tricolor stripe
            Center(
              child: Container(
                width: 100,
                height: 4,
                decoration: BoxDecoration(
                  gradient: IndiaGradients.tricolorHorizontal,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  /// A white rounded shadow card (dashboard card style).
  Widget _buildCard(Widget child) {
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
      child: child,
    );
  }

  /// Green icon in a soft green circle, then a bold title.
  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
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
            style: HomeDesign.headerStrong.copyWith(fontSize: 15, height: 1.25),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String content,
    IconData icon = Icons.article_rounded,
  }) {
    return _buildCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(icon, title),
          const SizedBox(height: 10),
          Text(
            SupportContacts.applyTo(content),
            style: HomeDesign.body.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildValueCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    bool showDivider = true,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: HomeDesign.line))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: HomeDesign.headerStrong.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: HomeDesign.body.copyWith(fontSize: 13, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlight(BuildContext context, IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 23, color: HomeDesign.brandGreen),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            label,
            style: HomeDesign.tileLabel.copyWith(color: HomeDesign.inkSoft),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem(
      BuildContext context, IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: HomeDesign.brandGreenSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 19, color: HomeDesign.brandGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: HomeDesign.caption),
              const SizedBox(height: 2),
              Text(
                value,
                style: HomeDesign.productName.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
