import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/my_coupons_page.dart';
import 'package:taksh_e_commerce/features/coupons/presentation/widgets/my_coupons_entry_card.dart';
import 'package:taksh_e_commerce/features/referral/presentation/refer_earn_page.dart';
import 'package:taksh_e_commerce/features/referral/presentation/widgets/refer_earn_entry_card.dart';
import 'package:taksh_e_commerce/core/constants/support_contacts.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/routing/app_routes.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/widgets/guest_auth_wall.dart';
import 'package:taksh_e_commerce/core/widgets/user_initials_avatar.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_event.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/address/presentation/pages/address_list_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/terms_conditions_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/about_us_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/privacy_policy_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/refund_policy_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/update_profile_details_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/delivery_boy_join_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/vendor_join_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/development_request_page.dart';
import 'package:taksh_e_commerce/features/wallet/presentation/pages/wallet_page.dart';
import 'package:taksh_e_commerce/features/app_review/presentation/app_review_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/widgets/wallet_note_banner.dart';
import 'package:taksh_e_commerce/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:taksh_e_commerce/features/wishlist/presentation/pages/wishlist_page.dart';
import 'package:taksh_e_commerce/features/profile/presentation/pages/your_accounts.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/development_request.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/core/error/exceptions.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/callback_bloc.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/callback_event.dart';
import 'package:taksh_e_commerce/features/profile/presentation/bloc/callback_state.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_state.dart';
import 'package:taksh_e_commerce/core/widgets/app_dialog.dart';

/// Profile page - displays user profile and settings
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLanguageExpanded = false;

  @override
  void initState() {
    super.initState();
    // Fetch latest profile data from server when page opens
    context.read<AuthBloc>().add(const AuthFetchProfileRequested());
  }

  static const Color _pageBackground = Color(0xFFF4F7F4);
  static const List<BoxShadow> _cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// White rounded shadow card shared by every block of this page.
  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: HomeDesign.cardRadius,
        border: Border.all(color: HomeDesign.line),
        boxShadow: _cardShadow,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            return _buildProfileContent(context, state);
          }
          if (state is Unauthenticated) {
            return const GuestAuthWall(
              redirectToRoute: AppRoutes.profile,
              contentLabel: 'your profile',
              icon: Icons.person_outline_rounded,
            );
          }
          return Center(
            child: CircularProgressIndicator(
              color: HomeDesign.brandGreen,
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, Authenticated state) {
    return CustomScrollView(
      slivers: [
        // Profile header card
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _buildProfileHeader(context, state),
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Container(
            color: Colors.transparent,
            child: Column(
              children: [
                const SizedBox(height: 12),

                // _buildStatsSection(context), // Removed as per design
                _buildQuickActions(context, state),

                const SizedBox(height: 20),

                _buildLanguageSection(context),

                const SizedBox(height: 20),
                _buildSectionCard(
                  context,
                  title: AppLocalizations.of(context)!.general,
                  items: [
                    _MenuItemData(
                      icon: Icons.location_on_rounded,
                      title: AppLocalizations.of(context)!.myAddress,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AddressListPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.group_add_rounded,
                      title: AppLocalizations.of(context)!.referEarnTitle,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ReferEarnPage(),
                          ),
                        );
                      },
                    ),
                    // My Coupons: the customer's coupon codes (active first).
                    _MenuItemData(
                      icon: Icons.card_giftcard_rounded,
                      title: AppLocalizations.of(context)!.myCouponsTitle,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MyCouponsPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.favorite_outline_rounded,
                      title: AppLocalizations.of(context)!.wishlist,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider.value(
                              value: getIt<WishlistCubit>(),
                              child: const WishlistPage(),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Preferences Section
                _buildSectionCard(
                  context,
                  title: AppLocalizations.of(context)!.earnings,
                  items: [
                    // Join leads: the Taksh team calls back and registers them in the panel.
                    _MenuItemData(
                      icon: Icons.delivery_dining_rounded,
                      title: AppLocalizations.of(context)!.joinAsDeliveryMan,
                      iconColor: AppColors.black,
                      onTap: () {
                        // Navigate to delivery boy join form
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DeliveryBoyJoinPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.store_rounded,
                      title: AppLocalizations.of(context)!.openVendor,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const VendorJoinPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.phone_android_rounded,
                      title: AppLocalizations.of(context)!.createApplication,
                      iconColor: AppColors.black,
                      onTap: () {
                        // Navigate to app development request form
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DevelopmentRequestPage(
                              requestType:
                                  DevelopmentRequestType.appDevelopment,
                            ),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.web_rounded,
                      title: AppLocalizations.of(context)!.createWebsite,
                      iconColor: AppColors.black,
                      onTap: () {
                        // Navigate to web development request form
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DevelopmentRequestPage(
                              requestType:
                                  DevelopmentRequestType.webDevelopment,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Support Section
                _buildSectionCard(
                  context,
                  title: AppLocalizations.of(context)!.helpSupport,
                  items: [
                    _MenuItemData(
                      icon: Icons.star_rate_rounded,
                      title: AppLocalizations.of(context)!.rateReviewTaksh,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AppReviewPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.help_outline_rounded,
                      title: AppLocalizations.of(context)!.helpAndSupport,
                      iconColor: AppColors.black,
                      onTap: () {
                        // Show support options (callback + email)
                        _showSupportOptionsDialog(context);
                      },
                    ),
                    // TEMPORARILY HIDDEN: Live Chat (WhatsApp). Uncomment to re-enable.
                    // _MenuItemData(
                    //   icon: Icons.chat_rounded,
                    //   title: AppLocalizations.of(context)!.liveChat,
                    //   iconColor: AppColors.black,
                    //   onTap: () async {
                    //     // Live-chat number comes from the admin panel.
                    //     final whatsappUrl = SupportContacts.whatsappUri();

                    //     if (await canLaunchUrl(whatsappUrl)) {
                    //       await launchUrl(
                    //         whatsappUrl,
                    //         mode: LaunchMode.externalApplication,
                    //       );
                    //     } else {
                    //       if (context.mounted) {
                    //         AppToastMessenger.of(context).showSnackBar(
                    //           SnackBar(
                    //             content: Text(
                    //               AppLocalizations.of(context)!.whatsappError,
                    //             ),
                    //           ),
                    //         );
                    //       }
                    //     }
                    //   },
                    // ),
                    _MenuItemData(
                      icon: Icons.business_rounded,
                      title: AppLocalizations.of(context)!.aboutUs,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AboutUsPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.description_rounded,
                      title: AppLocalizations.of(context)!.termsAndConditions,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TermsConditionsPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.shield_rounded,
                      title: AppLocalizations.of(context)!.privacyPolicy,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacyPolicyPage(),
                          ),
                        );
                      },
                    ),
                    _MenuItemData(
                      icon: Icons.currency_exchange_rounded,
                      title: AppLocalizations.of(context)!.refundPolicy,
                      iconColor: AppColors.black,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RefundPolicyPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Logout Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      label: Text(
                        AppLocalizations.of(context)!.logout,
                        style: HomeDesign.headerStrong.copyWith(
                          fontSize: 15,
                          color: HomeDesign.discountRed,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: HomeDesign.discountRed,
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: HomeDesign.discountRed,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Delete account (Google Play: in-app account deletion)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => _showDeleteAccountDialog(context),
                      style: TextButton.styleFrom(
                        foregroundColor: HomeDesign.discountRed,
                      ),
                      child: Text(
                        'Delete account',
                        style: HomeDesign.body.copyWith(
                          color: HomeDesign.discountRed,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  AppLocalizations.of(context)!.version('1.0.0'),
                  style: HomeDesign.caption,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Header shadow card: avatar in a green ring, name, phone / email and an
  /// edit action.
  Widget _buildProfileHeader(BuildContext context, Authenticated state) {
    final mobile = state.user.mobile;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: HomeDesign.brandGreen, width: 2.5),
            ),
            child: UserInitialsAvatar(
              name: state.user.name,
              imageUrl: state.user.profileImage,
              size: AvatarSize.lg,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.user.name?.isNotEmpty == true
                      ? state.user.name!
                      : 'Your account',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HomeDesign.headerStrong.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                if (mobile.isNotEmpty)
                  _buildContactLine(Icons.phone_rounded, mobile),
                _buildContactLine(
                  Icons.email_outlined,
                  state.user.email?.isNotEmpty == true
                      ? state.user.email!
                      : 'Your account',
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: HomeDesign.brandGreenSoft,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UpdateProfileDetailsPage(),
                  ),
                );
              },
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Icon(
                  Icons.edit_rounded,
                  color: HomeDesign.brandGreen,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: 14, color: HomeDesign.inkMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: HomeDesign.caption.copyWith(
                fontSize: 12.5,
                color: HomeDesign.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bold title shown above a group card.
  Widget _buildGroupTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: HomeDesign.headerStrong.copyWith(fontSize: 15),
      ),
    );
  }

  /// One list row of a group card: tinted circle icon, bold title, trailing.
  Widget _buildRow({
    required IconData icon,
    required String title,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: HomeDesign.brandGreen, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: HomeDesign.productName.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection(BuildContext context) {
    final splashState = context.watch<SplashCubit>().state;
    String currentLangCode = 'en';

    if (splashState is SplashCompleted) {
      currentLangCode = splashState.locale.languageCode;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGroupTitle(AppLocalizations.of(context)!.preferences),
          const SizedBox(height: 10),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: _cardDecoration,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  // Language Header
                  _buildRow(
                    icon: Icons.language_rounded,
                    title: AppLocalizations.of(context)!.language,
                    trailing: Icon(
                      _isLanguageExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: HomeDesign.inkMuted,
                      size: 24,
                    ),
                    onTap: () {
                      setState(() {
                        _isLanguageExpanded = !_isLanguageExpanded;
                      });
                    },
                  ),
                  // Dropdown Options
                  if (_isLanguageExpanded)
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        children: [
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: HomeDesign.line,
                          ),
                          const SizedBox(height: 12),
                          _buildLanguageOption(
                            context,
                            AppLocalizations.of(context)!.english,
                            'en',
                            currentLangCode == 'en',
                          ),
                          const SizedBox(height: 8),
                          _buildLanguageOption(
                            context,
                            AppLocalizations.of(context)!.hindi,
                            'hi',
                            currentLangCode == 'hi',
                          ),
                          const SizedBox(height: 8),
                          _buildLanguageOption(
                            context,
                            AppLocalizations.of(context)!.gujarati,
                            'gu',
                            currentLangCode == 'gu',
                          ),
                          const SizedBox(height: 8),
                          _buildLanguageOption(
                            context,
                            AppLocalizations.of(context)!.marathi,
                            'mr',
                            currentLangCode == 'mr',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    String label,
    String langCode,
    bool isSelected,
  ) {
    IconData flagIcon;
    if (langCode == 'en') {
      flagIcon = Icons.language_rounded;
    } else {
      flagIcon = Icons.translate_rounded;
    }

    return InkWell(
      onTap: () {
        // Update app locale via SplashCubit
        context.read<SplashCubit>().updateLocale(Locale(langCode));

        AppToastMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.languageChanged(label)),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? HomeDesign.brandGreenSoft : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? HomeDesign.brandGreen : HomeDesign.line,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              flagIcon,
              color: isSelected ? HomeDesign.brandGreen : HomeDesign.inkMuted,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: HomeDesign.productName.copyWith(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? HomeDesign.brandGreen : HomeDesign.inkSoft,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: HomeDesign.brandGreen,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Authenticated state) {
    final hasBirthday = state.user.birthday?.isNotEmpty == true;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // My Wallet banner (₹100 notes) — opens the wallet / gift cards page.
          WalletNoteBanner(
            title: AppLocalizations.of(context)!.myWalletBannerTitle,
            subtitle: AppLocalizations.of(context)!.myWalletBannerSubtitle,
            cta: AppLocalizations.of(context)!.myWalletBannerCta,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BlocProvider(
                    create: (context) => getIt<WalletCubit>()..loadWallet(),
                    child: const WalletPage(),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // My Coupons (ticket card with the number ready to use).
          const MyCouponsEntryCard(),
          const SizedBox(height: 12),
          // Refer & Earn (code to share, reward for each friend who joins).
          const ReferEarnEntryCard(),
          const SizedBox(height: 12),
          // Your Accounts
          _buildWideActionCard(
            context,
            icon: Icons.shopping_basket_rounded,
            title: 'Your Accounts',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const YourAccountsPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // Birthday Banner
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: HomeDesign.shopTile,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: HomeDesign.cardRadius,
              border: Border.all(color: HomeDesign.line),
              boxShadow: _cardShadow,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UpdateProfileDetailsPage(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasBirthday ? 'Your birthday' : 'Add your birthday',
                              style: HomeDesign.headerStrong,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasBirthday
                                  ? state.user.birthday!
                                  : 'Enter details >',
                              style: HomeDesign.viewAll.copyWith(fontSize: 13.5),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: HomeDesign.softShadow,
                        ),
                        child: Icon(
                          Icons.card_giftcard_rounded,
                          size: 28,
                          color: HomeDesign.orange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Full-width quick action row: tinted icon, title, chevron.
  Widget _buildWideActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: HomeDesign.brandGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: HomeDesign.tileLabel.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: HomeDesign.ink,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required List<_MenuItemData> items,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGroupTitle(title),
          const SizedBox(height: 10),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: _cardDecoration,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: List.generate(
                  items.length,
                  (index) => Column(
                    children: [
                      _buildMenuItem(context, item: items[index]),
                      if (index < items.length - 1)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          indent: 66,
                          endIndent: 14,
                          color: HomeDesign.line,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {required _MenuItemData item}) {
    return _buildRow(
      icon: item.icon,
      title: item.title,
      onTap: item.onTap,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: HomeDesign.inkMuted,
        size: 24,
      ),
    );
  }

  /// Asks for confirmation, deletes the account on the server, then logs out on this device.
  void _showDeleteAccountDialog(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
    bool busy = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setDialogState) => AppAlertDialog(
          tone: AppDialogTone.danger,
          iconData: Icons.person_remove_rounded,
          title: const Text('Delete account?'),
          content: const Text(
            'This permanently deletes your Taksh account: your profile, saved '
            'addresses and sign-ins are removed and you will be logged out. '
            'Order and invoice records are kept as the law requires, without '
            'your name.\n\nThis cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: busy
                  ? null
                  : () async {
                      setDialogState(() => busy = true);
                      try {
                        await getIt<ApiClient>().post(
                          ApiConstants.deleteAccount,
                          data: {'confirm': true},
                        );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        // Ends the session on this device the same way Logout does.
                        authBloc.add(const AuthLogoutRequested());
                      } catch (e) {
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                        if (context.mounted) {
                          AppErrorToast.show(
                            context,
                            message: e is AppException ? e.message : null,
                          );
                        }
                      }
                    },
              child: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AppAlertDialog(
        tone: AppDialogTone.danger,
        iconData: Icons.logout_rounded,
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  /// Show callback request confirmation dialog
  void _showSupportOptionsDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.grey300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                l10n.helpAndSupport,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.chooseHowToReachUs,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grey600,
                ),
              ),
              const SizedBox(height: 20),
              // Request Callback option
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.phone_callback_rounded,
                    color: AppColors.secondaryGreen,
                  ),
                ),
                title: Text(
                  l10n.requestCallback,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  l10n.requestCallbackDescription,
                  style: const TextStyle(
                    color: AppColors.grey600,
                    fontSize: 13,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(bottomSheetContext).pop();
                  _showCallbackConfirmationDialog(context);
                },
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              // Email Support option
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.email_rounded,
                    color: AppColors.primaryOrange,
                  ),
                ),
                title: Text(
                  l10n.emailSupport,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  SupportContacts.applyTo(l10n.emailSupportDescription),
                  style: const TextStyle(
                    color: AppColors.grey600,
                    fontSize: 13,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.of(bottomSheetContext).pop();
                  final emailUri = SupportContacts.mailtoUri(
                    subject: 'Support Request',
                  );
                  if (await canLaunchUrl(emailUri)) {
                    await launchUrl(emailUri);
                  } else {
                    if (context.mounted) {
                      AppToastMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            SupportContacts.applyTo(l10n.emailAppError),
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showCallbackConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider(
        create: (context) => getIt<CallbackBloc>(),
        child: BlocConsumer<CallbackBloc, CallbackState>(
          listener: (context, state) {
            if (state is CallbackRequestSuccess) {
              Navigator.of(dialogContext).pop();
              AppToastMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.secondaryGreen,
                ),
              );
            } else if (state is CallbackError) {
              Navigator.of(dialogContext).pop();
              AppErrorToast.show(context);
            }
          },
          builder: (context, state) {
            final isLoading = state is CallbackLoading;

            return AppAlertDialog(
              iconData: Icons.phone_callback_rounded,
              title: const Text('Request Callback'),
              content: const Text(
                'Do you need a callback from our support team? We will get in touch with you shortly.',
              ),
              actions: [
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          context.read<CallbackBloc>().add(
                            const CallbackRequested(),
                          );
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Yes, Call Me'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String title;
  final Color iconColor;
  final VoidCallback onTap;

  _MenuItemData({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.onTap,
  });
}
