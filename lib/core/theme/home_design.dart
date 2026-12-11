import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taksh_e_commerce/core/theme/app_palette.dart';

/// Design tokens of the common home (and the screens it opens: categories,
/// search, shop products). Taken from the home reference design: white page,
/// deep green brand, orange call to action, pale tinted tiles.
///
/// Widgets of the common home read their colours, radii, shadows and text
/// styles from here only.
class HomeDesign {
  HomeDesign._();

  // ---------------------------------------------------------------- colours
  // Brand colours follow the admin's App Theme (see AppPalette); the names are
  // kept from the original green design.
  static Color get brandGreen => AppThemeController.palette.primary;
  static Color get brandGreenDark => AppThemeController.palette.primaryDark;
  static Color get brandGreenSoft => AppThemeController.palette.primarySoft;
  static Color get orange => AppThemeController.palette.accent;
  static Color get orangeDark => AppThemeController.palette.accentDark;

  /// Lighter start of the add-to-cart gradient (ends in AppColors.secondaryGreen).
  static Color get ctaLight => AppThemeController.palette.ctaLight;

  /// Darker start of the page-header gradient (ends in AppColors.primaryOrange).
  static Color get headerStart => AppThemeController.palette.headerStart;
  static const Color discountRed = Color(0xFFE12D2E);
  static const Color starYellow = Color(0xFFF7A600);

  static const Color page = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF121212);
  static const Color inkSoft = Color(0xFF4A4F55);
  static const Color inkMuted = Color(0xFF8A9096);
  static const Color line = Color(0xFFE8EDE9);

  /// Title ink of the Services tile and the promo banner's first line.
  static Color get heroInk => AppThemeController.palette.heroInk;
  static Color get searchBorder => AppThemeController.palette.searchBorder;

  /// Quick delivery tag.
  static Color get quickTagBg => AppThemeController.palette.quickTagBg;
  static Color get quickTagInk => AppThemeController.palette.quickTagInk;

  /// Standard delivery tag.
  static const Color standardTagBg = Color(0xFFF1F3F5);
  static const Color standardTagInk = Color(0xFF52585E);

  /// Hero tiles (Services green, Shop orange).
  static List<Color> get servicesTile => AppThemeController.palette.servicesTile;
  static List<Color> get shopTile => AppThemeController.palette.shopTile;

  /// "Daily Essentials at Best Prices!" promo banner (light green wash).
  static List<Color> get promoBanner => AppThemeController.palette.promoBanner;

  /// Pale backgrounds that rotate over category and service tiles.
  static const List<Color> tileTints = [
    Color(0xFFF4FAEE),
    Color(0xFFFDF6EC),
    Color(0xFFF1F8FB),
    Color(0xFFF6F2FB),
    Color(0xFFFEF3EE),
    Color(0xFFF2F9F5),
  ];

  static Color tint(int index) => tileTints[index % tileTints.length];

  // ---------------------------------------------------------------- spacing
  static const double pagePadding = 16;

  /// Products shown side by side in every product row / grid of the app.
  static const int productsPerRow = 3;
  static const double sectionGap = 22;
  static const double itemGap = 10;

  // ---------------------------------------------------------------- radius
  static const double radiusCard = 16;
  static const double radiusTile = 14;
  static const double radiusPill = 30;
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(radiusCard));
  static const BorderRadius tileRadius = BorderRadius.all(Radius.circular(radiusTile));

  // ---------------------------------------------------------------- shadows
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
  ];

  // ---------------------------------------------------------------- type
  static TextStyle _base(double size, FontWeight weight, Color color, {double? height}) =>
      GoogleFonts.nunito(fontSize: size, fontWeight: weight, color: color, height: height);

  static TextStyle get sectionTitle => _base(20, FontWeight.w900, ink);
  static TextStyle get viewAll => _base(14, FontWeight.w700, brandGreen);
  static TextStyle get heroTitle => _base(26, FontWeight.w900, heroInk, height: 1.05);
  static TextStyle get heroBody => _base(13, FontWeight.w600, inkSoft, height: 1.25);
  static TextStyle get tileLabel => _base(12, FontWeight.w700, ink, height: 1.15);
  static TextStyle get productName => _base(13, FontWeight.w700, ink, height: 1.2);
  static TextStyle get price => _base(17, FontWeight.w900, ink);
  static TextStyle get mrp => _base(11.5, FontWeight.w600, inkMuted).copyWith(
        decoration: TextDecoration.lineThrough,
        decorationColor: inkMuted,
      );
  static TextStyle get tag => _base(10.5, FontWeight.w800, quickTagInk, height: 1.1);
  static TextStyle get badge => _base(10, FontWeight.w900, Colors.white, height: 1);
  static TextStyle get caption => _base(11.5, FontWeight.w600, inkMuted);
  static TextStyle get headerSmall => _base(11.5, FontWeight.w600, inkSoft);
  static TextStyle get headerStrong => _base(16, FontWeight.w900, ink);
  static TextStyle get searchHint => _base(14, FontWeight.w600, inkMuted);
  static TextStyle get body => _base(13.5, FontWeight.w600, inkSoft, height: 1.35);
  static TextStyle get promoTitle =>
      _base(24, FontWeight.w900, heroInk, height: 1.05).copyWith(fontStyle: FontStyle.italic);
  static TextStyle get navLabel => _base(12, FontWeight.w600, ink, height: 1.1);

  // ---------------------------------------------------------------- assets
  static const String logoAsset = 'assets/images/logo/taksh_logo_tight.png';
  static const String servicesHeroAsset = 'assets/images/home/services_hero.png';
  static const String shopHeroAsset = 'assets/images/home/shop_hero.png';
}
