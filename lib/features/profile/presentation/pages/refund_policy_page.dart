import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/constants/legal_constants.dart';

/// Refund Policy page - displays refund and return policy
class RefundPolicyPage extends StatelessWidget {
  const RefundPolicyPage({super.key});

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const Color _innerTileBackground = Color(0xFFF8FAF8);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.refundPolicy,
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
              icon: Icons.currency_exchange_rounded,
              title: AppLocalizations.of(context)!.refundPolicy,
              lastUpdated: AppLocalizations.of(context)!
                  .lastUpdated(LegalConstants.policiesLastUpdated),
            ),

            // Introduction
            _buildSection(
              context,
              icon: Icons.handshake_outlined,
              title: AppLocalizations.of(context)!.refundCommitmentTitle,
              content: AppLocalizations.of(context)!.refundCommitmentContent,
              children: [
                _buildNote(
                  icon: Icons.info_outline_rounded,
                  color: AppColors.info,
                  text: AppLocalizations.of(context)!.refundReadPolicy,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.task_alt_rounded,
              title: AppLocalizations.of(context)!.refundEligibilityTitle,
              content: AppLocalizations.of(context)!.refundEligibilityContent,
              children: [
                _buildListItems(
                  context,
                  [
                    AppLocalizations.of(context)!.refundEligibilityItem1,
                    AppLocalizations.of(context)!.refundEligibilityItem2,
                    AppLocalizations.of(context)!.refundEligibilityItem3,
                    AppLocalizations.of(context)!.refundEligibilityItem4,
                    AppLocalizations.of(context)!.refundEligibilityItem5,
                  ],
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.do_not_disturb_alt_rounded,
              title: AppLocalizations.of(context)!.refundNonReturnableTitle,
              content: AppLocalizations.of(context)!.refundNonReturnableContent,
              children: [
                _buildListItems(
                  context,
                  [
                    AppLocalizations.of(context)!.refundNonReturnableItem1,
                    AppLocalizations.of(context)!.refundNonReturnableItem2,
                    AppLocalizations.of(context)!.refundNonReturnableItem3,
                    AppLocalizations.of(context)!.refundNonReturnableItem4,
                    AppLocalizations.of(context)!.refundNonReturnableItem5,
                    AppLocalizations.of(context)!.refundNonReturnableItem6,
                  ],
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.route_rounded,
              title: AppLocalizations.of(context)!.refundProcessTitle,
              content: AppLocalizations.of(context)!.refundProcessContent,
              children: [
                _buildStepCard(
                  context,
                  step: '1',
                  title: AppLocalizations.of(context)!.refundStep1Title,
                  description: AppLocalizations.of(context)!.refundStep1Desc,
                  icon: Icons.assignment_return_rounded,
                  color: AppColors.primaryOrange,
                ),
                _buildStepCard(
                  context,
                  step: '2',
                  title: AppLocalizations.of(context)!.refundStep2Title,
                  description: AppLocalizations.of(context)!.refundStep2Desc,
                  icon: Icons.check_circle_outline_rounded,
                  color: AppColors.info,
                ),
                _buildStepCard(
                  context,
                  step: '3',
                  title: AppLocalizations.of(context)!.refundStep3Title,
                  description: AppLocalizations.of(context)!.refundStep3Desc,
                  icon: Icons.inventory_2_rounded,
                  color: AppColors.warning,
                ),
                _buildStepCard(
                  context,
                  step: '4',
                  title: AppLocalizations.of(context)!.refundStep4Title,
                  description: AppLocalizations.of(context)!.refundStep4Desc,
                  icon: Icons.local_shipping_rounded,
                  color: HomeDesign.brandGreen,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.schedule_rounded,
              title: AppLocalizations.of(context)!.refundTimelineTitle,
              content: AppLocalizations.of(context)!.refundTimelineContent,
              children: [
                const SizedBox(height: 12),
                _buildTimelineItem(
                  context,
                  day: AppLocalizations.of(context)!.refundTimelineItem1Day,
                  description:
                      AppLocalizations.of(context)!.refundTimelineItem1Desc,
                ),
                _buildTimelineItem(
                  context,
                  day: AppLocalizations.of(context)!.refundTimelineItem2Day,
                  description:
                      AppLocalizations.of(context)!.refundTimelineItem2Desc,
                ),
                _buildTimelineItem(
                  context,
                  day: AppLocalizations.of(context)!.refundTimelineItem3Day,
                  description:
                      AppLocalizations.of(context)!.refundTimelineItem3Desc,
                ),
                _buildNote(
                  icon: Icons.access_time_rounded,
                  color: AppColors.warning,
                  text: AppLocalizations.of(context)!.refundProcessingNote,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.account_balance_wallet_outlined,
              title: AppLocalizations.of(context)!.refundMethodsTitle,
              content: AppLocalizations.of(context)!.refundMethodsContent,
              children: [
                _buildRefundMethodCard(
                  context,
                  icon: Icons.account_balance_wallet_rounded,
                  title:
                      AppLocalizations.of(context)!.refundMethodOriginalTitle,
                  description:
                      AppLocalizations.of(context)!.refundMethodOriginalDesc,
                  days: AppLocalizations.of(context)!.refundMethodOriginalDays,
                ),
                _buildRefundMethodCard(
                  context,
                  icon: Icons.swap_horiz_rounded,
                  title: AppLocalizations.of(context)!.refundMethodCreditTitle,
                  description:
                      AppLocalizations.of(context)!.refundMethodCreditDesc,
                  days: AppLocalizations.of(context)!.refundMethodCreditDays,
                ),
                _buildRefundMethodCard(
                  context,
                  icon: Icons.credit_card_rounded,
                  title: AppLocalizations.of(context)!.refundMethodBankTitle,
                  description: AppLocalizations.of(context)!.refundMethodBankDesc,
                  days: AppLocalizations.of(context)!.refundMethodBankDays,
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.broken_image_outlined,
              title: AppLocalizations.of(context)!.refundDamagedTitle,
              content: AppLocalizations.of(context)!.refundDamagedContent,
            ),

            _buildSection(
              context,
              icon: Icons.error_outline_rounded,
              title: AppLocalizations.of(context)!.refundWrongTitle,
              content: AppLocalizations.of(context)!.refundWrongContent,
            ),

            _buildSection(
              context,
              icon: Icons.pie_chart_outline_rounded,
              title: AppLocalizations.of(context)!.refundPartialTitle,
              content: AppLocalizations.of(context)!.refundPartialContent,
              children: [
                _buildListItems(
                  context,
                  [
                    AppLocalizations.of(context)!.refundPartialItem1,
                    AppLocalizations.of(context)!.refundPartialItem2,
                    AppLocalizations.of(context)!.refundPartialItem3,
                    AppLocalizations.of(context)!.refundPartialItem4,
                  ],
                ),
              ],
            ),

            _buildSection(
              context,
              icon: Icons.swap_horiz_rounded,
              title: AppLocalizations.of(context)!.refundExchangeTitle,
              content: AppLocalizations.of(context)!.refundExchangeContent,
            ),

            _buildSection(
              context,
              icon: Icons.cancel_outlined,
              title: AppLocalizations.of(context)!.refundCancelTitle,
              content: AppLocalizations.of(context)!.refundCancelContent,
            ),

            _buildSection(
              context,
              icon: Icons.support_agent_rounded,
              title: AppLocalizations.of(context)!.refundContactTitle,
              content: AppLocalizations.of(context)!.refundContactContent,
            ),

            // Customer Satisfaction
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
                      Icons.thumb_up_rounded,
                      color: HomeDesign.brandGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.refundSatisfactionTitle,
                          style: HomeDesign.headerStrong.copyWith(
                            fontSize: 15,
                            color: HomeDesign.heroInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!
                              .refundSatisfactionContent,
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

  Widget _buildStepCard(
    BuildContext context, {
    required String step,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _innerTileBackground,
        borderRadius: HomeDesign.tileRadius,
        border: Border.all(color: HomeDesign.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(icon, color: color, size: 21),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(
                          HomeDesign.radiusPill,
                        ),
                      ),
                      child: Text(
                        'Step $step',
                        style: HomeDesign.tag.copyWith(color: color),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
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

  Widget _buildTimelineItem(
    BuildContext context, {
    required String day,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 74,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            ),
            child: Text(
              day,
              style: HomeDesign.tag.copyWith(
                fontSize: 11.5,
                color: HomeDesign.brandGreenDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                description,
                style: HomeDesign.body.copyWith(height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundMethodCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required String days,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _innerTileBackground,
        borderRadius: HomeDesign.tileRadius,
        border: Border.all(color: HomeDesign.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: HomeDesign.brandGreen, size: 21),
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
                const SizedBox(height: 2),
                Text(
                  description,
                  style: HomeDesign.caption.copyWith(
                    fontSize: 12,
                    color: HomeDesign.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
            ),
            child: Text(
              days,
              style: HomeDesign.tag.copyWith(color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}
