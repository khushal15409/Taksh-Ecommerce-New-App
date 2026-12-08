import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens of the common home (and the screens it opens: categories,
/// search, shop products). Taken from the home reference design: white page,
/// deep green brand, orange call to action, pale tinted tiles.
///
/// Widgets of the common home read their colours, radii, shadows and text
/// styles from here only.
class HomeDesign {
  HomeDesign._();

  // ---------------------------------------------------------------- colours
  static const Color brandGreen = Color(0xFF0E7A32);
  static const Color brandGreenDark = Color(0xFF075A22);
  static const Color brandGreenSoft = Color(0xFFE4F8E5);
  static const Color orange = Color(0xFFFB7208);
  static const Color orangeDark = Color(0xFFD82900);
  static const Color discountRed = Color(0xFFE12D2E);
  static const Color starYellow = Color(0xFFF7A600);

  static const Color page = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF121212);
  static const Color inkSoft = Color(0xFF4A4F55);
  static const Color inkMuted = Color(0xFF8A9096);
  static const Color line = Color(0xFFE8EDE9);

  /// Title ink of the Services tile and the promo banner's first line.
  static const Color heroInk = Color(0xFF0F2A17);
  static const Color searchBorder = Color(0xFFCDE8D3);

  /// Quick delivery tag.
  static const Color quickTagBg = Color(0xFFE3F6E8);
  static const Color quickTagInk = Color(0xFF0B6B38);

  /// Standard delivery tag.
  static const Color standardTagBg = Color(0xFFF1F3F5);
  static const Color standardTagInk = Color(0xFF52585E);

  /// Hero tiles (Services green, Shop orange).
  static const List<Color> servicesTile = [Color(0xFFEAF9E5), Color(0xFFD9F2CF)];
  static const List<Color> shopTile = [Color(0xFFFEF2E1), Color(0xFFFFE0B5)];

  /// "Daily Essentials at Best Prices!" promo banner (light green wash).
  static const List<Color> promoBanner = [Color(0xFFF3FBEA), Color(0xFFDDF2C9)];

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
