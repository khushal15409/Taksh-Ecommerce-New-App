import 'package:flutter/painting.dart';

/// What falls / floats over the screen during a festival.
enum FestivalParticle {
  /// Snowflakes falling (Christmas).
  snow,

  /// Kites floating up with a swaying tail (Uttarayan).
  kite,

  /// Glowing sparks rising (Diwali diyas, Lohri bonfire).
  spark,

  /// Small paper pieces tumbling down (New Year, Republic Day...).
  confetti,

  /// Soft colour clouds drifting (Holi).
  powder,

  /// Hearts rising (Valentine's Day).
  heart,

  /// Stars twinkling in place (Eid, Shivratri).
  star,

  /// Flower petals tumbling down (marigold festivals).
  petal,
}

/// The hanging decoration at the top of the festival banner.
enum BuntingKind {
  /// Triangle flags on a string.
  flags,

  /// Light bulbs on a wire (fairy lights).
  bulbs,

  /// Marigold toran: flower strings hanging down.
  marigold,

  /// Mango-leaf toran.
  leaves,
}

/// The look of one festival: banner colours, illustration, hanging decoration and
/// animation. The server only sends the festival key and texts; everything you see
/// lives here, so a bad server value can never break a screen.
class FestivalStyle {
  final String key;

  /// Banner gradient (dark enough for white text).
  final List<Color> banner;

  /// Main festive colour (glow, chips, soft page wash).
  final Color accent;

  /// Picture on the banner (assets/images/festival/).
  final String illustration;

  final List<FestivalParticle> particles;
  final List<Color> particleColors;

  final BuntingKind bunting;
  final List<Color> buntingColors;

  /// How many pieces fly at once over a whole screen.
  final int density;

  const FestivalStyle({
    required this.key,
    required this.banner,
    required this.accent,
    required this.illustration,
    required this.particles,
    required this.particleColors,
    required this.bunting,
    required this.buntingColors,
    this.density = 16,
  });

  static const String _dir = 'assets/images/festival';

  static const _saffron = Color(0xFFFF9933);
  static const _indiaGreen = Color(0xFF138808);
  static const _navy = Color(0xFF1E3A8A);
  static const _white = Color(0xFFFFFFFF);
  static const _gold = Color(0xFFFACC15);
  static const _marigold = Color(0xFFF97316);

  static const List<FestivalStyle> all = [
    FestivalStyle(
      key: 'new_year',
      banner: [Color(0xFF312E81), Color(0xFF7C3AED)],
      accent: Color(0xFF7C3AED),
      illustration: '$_dir/fireworks.svg',
      particles: [FestivalParticle.confetti, FestivalParticle.star],
      particleColors: [_gold, Color(0xFFF472B6), Color(0xFF38BDF8), Color(0xFFA78BFA)],
      bunting: BuntingKind.bulbs,
      buntingColors: [_gold, Color(0xFFF472B6), Color(0xFF38BDF8)],
    ),
    FestivalStyle(
      key: 'lohri',
      banner: [Color(0xFF9A3412), Color(0xFFEA580C)],
      accent: Color(0xFFEA580C),
      illustration: '$_dir/bonfire.svg',
      particles: [FestivalParticle.spark],
      particleColors: [Color(0xFFF97316), _gold, Color(0xFFFDBA74)],
      bunting: BuntingKind.flags,
      buntingColors: [_marigold, _gold, Color(0xFFDC2626)],
      density: 14,
    ),
    FestivalStyle(
      key: 'makar_sankranti',
      banner: [Color(0xFF0369A1), Color(0xFF0EA5E9)],
      accent: Color(0xFF0EA5E9),
      illustration: '$_dir/kites.svg',
      particles: [FestivalParticle.kite],
      particleColors: [Color(0xFFF43F5E), Color(0xFF2563EB), _gold, Color(0xFF22C55E), Color(0xFFA855F7), _marigold],
      bunting: BuntingKind.flags,
      buntingColors: [Color(0xFFF43F5E), _gold, Color(0xFF2563EB), Color(0xFF22C55E)],
      density: 9,
    ),
    FestivalStyle(
      key: 'pongal',
      banner: [Color(0xFF166534), Color(0xFF65A30D)],
      accent: Color(0xFF65A30D),
      illustration: '$_dir/pot.svg',
      particles: [FestivalParticle.petal],
      particleColors: [_marigold, _gold, Color(0xFFFB923C)],
      bunting: BuntingKind.leaves,
      buntingColors: [Color(0xFF15803D), Color(0xFF65A30D)],
    ),
    FestivalStyle(
      key: 'republic_day',
      banner: [Color(0xFFC2410C), Color(0xFF15803D)],
      accent: _saffron,
      illustration: '$_dir/flag.svg',
      particles: [FestivalParticle.confetti],
      particleColors: [_saffron, _indiaGreen, _navy, Color(0xFFE2E8F0)],
      bunting: BuntingKind.flags,
      buntingColors: [_saffron, _white, _indiaGreen],
    ),
    FestivalStyle(
      key: 'valentines',
      banner: [Color(0xFF9F1239), Color(0xFFE11D48)],
      accent: Color(0xFFE11D48),
      illustration: '$_dir/hearts.svg',
      particles: [FestivalParticle.heart],
      particleColors: [Color(0xFFE11D48), Color(0xFFFB7185), Color(0xFFF9A8D4)],
      bunting: BuntingKind.bulbs,
      buntingColors: [Color(0xFFFB7185), _white, Color(0xFFF9A8D4)],
      density: 12,
    ),
    FestivalStyle(
      key: 'maha_shivratri',
      banner: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
      accent: Color(0xFF3B82F6),
      illustration: '$_dir/diya.svg',
      particles: [FestivalParticle.star, FestivalParticle.spark],
      particleColors: [Color(0xFF93C5FD), _gold, Color(0xFFE0E7FF)],
      bunting: BuntingKind.bulbs,
      buntingColors: [Color(0xFF93C5FD), _white, _gold],
    ),
    FestivalStyle(
      key: 'holi',
      banner: [Color(0xFFBE185D), Color(0xFFF59E0B)],
      accent: Color(0xFFEC4899),
      illustration: '$_dir/holi.svg',
      particles: [FestivalParticle.powder, FestivalParticle.confetti],
      particleColors: [Color(0xFFEC4899), Color(0xFF22C55E), Color(0xFFF59E0B), Color(0xFF3B82F6), Color(0xFFA855F7)],
      bunting: BuntingKind.flags,
      buntingColors: [Color(0xFFEC4899), Color(0xFF22C55E), Color(0xFFF59E0B), Color(0xFF3B82F6)],
    ),
    FestivalStyle(
      key: 'gudi_padwa',
      banner: [Color(0xFFC2410C), Color(0xFFF97316)],
      accent: _marigold,
      illustration: '$_dir/marigold.svg',
      particles: [FestivalParticle.petal],
      particleColors: [_marigold, _gold, Color(0xFFFB923C)],
      bunting: BuntingKind.marigold,
      buntingColors: [_marigold, _gold],
    ),
    FestivalStyle(
      key: 'baisakhi',
      banner: [Color(0xFFA16207), Color(0xFFEAB308)],
      accent: Color(0xFFEAB308),
      illustration: '$_dir/wheat.svg',
      particles: [FestivalParticle.confetti],
      particleColors: [_gold, Color(0xFFF59E0B), Color(0xFFDC2626)],
      bunting: BuntingKind.flags,
      buntingColors: [_gold, _marigold, Color(0xFFDC2626)],
    ),
    FestivalStyle(
      key: 'eid',
      banner: [Color(0xFF064E3B), Color(0xFF059669)],
      accent: Color(0xFF059669),
      illustration: '$_dir/lantern_moon.svg',
      particles: [FestivalParticle.star],
      particleColors: [_gold, Color(0xFFFEF3C7), Color(0xFF6EE7B7)],
      bunting: BuntingKind.bulbs,
      buntingColors: [_gold, Color(0xFF6EE7B7), _white],
      density: 14,
    ),
    FestivalStyle(
      key: 'raksha_bandhan',
      banner: [Color(0xFF9D174D), Color(0xFFDB2777)],
      accent: Color(0xFFDB2777),
      illustration: '$_dir/rakhi.svg',
      particles: [FestivalParticle.petal, FestivalParticle.star],
      particleColors: [Color(0xFFF472B6), _gold, Color(0xFFFBCFE8)],
      bunting: BuntingKind.marigold,
      buntingColors: [Color(0xFFF472B6), _gold],
    ),
    FestivalStyle(
      key: 'independence_day',
      banner: [Color(0xFFC2410C), Color(0xFF15803D)],
      accent: _saffron,
      illustration: '$_dir/flag.svg',
      particles: [FestivalParticle.confetti],
      particleColors: [_saffron, _indiaGreen, _navy, Color(0xFFE2E8F0)],
      bunting: BuntingKind.flags,
      buntingColors: [_saffron, _white, _indiaGreen],
    ),
    FestivalStyle(
      key: 'janmashtami',
      banner: [Color(0xFF1E40AF), Color(0xFF0EA5E9)],
      accent: Color(0xFF0EA5E9),
      illustration: '$_dir/flute.svg',
      particles: [FestivalParticle.star, FestivalParticle.spark],
      particleColors: [_gold, Color(0xFF7DD3FC), Color(0xFF22C55E)],
      bunting: BuntingKind.marigold,
      buntingColors: [_marigold, _gold],
    ),
    FestivalStyle(
      key: 'ganesh_chaturthi',
      banner: [Color(0xFFC2410C), Color(0xFFF97316)],
      accent: _marigold,
      illustration: '$_dir/marigold.svg',
      particles: [FestivalParticle.petal],
      particleColors: [_marigold, _gold, Color(0xFFDC2626)],
      bunting: BuntingKind.marigold,
      buntingColors: [_marigold, _gold],
    ),
    FestivalStyle(
      key: 'onam',
      banner: [Color(0xFF166534), Color(0xFFCA8A04)],
      accent: Color(0xFFCA8A04),
      illustration: '$_dir/marigold.svg',
      particles: [FestivalParticle.petal],
      particleColors: [_gold, _marigold, Color(0xFFF472B6), Color(0xFF22C55E)],
      bunting: BuntingKind.leaves,
      buntingColors: [Color(0xFF15803D), Color(0xFF65A30D)],
    ),
    FestivalStyle(
      key: 'navratri',
      banner: [Color(0xFF831843), Color(0xFFDB2777)],
      accent: Color(0xFFDB2777),
      illustration: '$_dir/dandiya.svg',
      particles: [FestivalParticle.confetti, FestivalParticle.star],
      particleColors: [Color(0xFFF472B6), _gold, Color(0xFF22C55E), Color(0xFF3B82F6), Color(0xFFA855F7)],
      bunting: BuntingKind.flags,
      buntingColors: [Color(0xFFF472B6), _gold, Color(0xFF22C55E), Color(0xFF3B82F6)],
    ),
    FestivalStyle(
      key: 'durga_puja',
      banner: [Color(0xFF991B1B), Color(0xFFDC2626)],
      accent: Color(0xFFDC2626),
      illustration: '$_dir/marigold.svg',
      particles: [FestivalParticle.petal],
      particleColors: [Color(0xFFDC2626), _marigold, _gold],
      bunting: BuntingKind.marigold,
      buntingColors: [_marigold, Color(0xFFDC2626)],
    ),
    FestivalStyle(
      key: 'dussehra',
      banner: [Color(0xFF9A3412), Color(0xFFF97316)],
      accent: _marigold,
      illustration: '$_dir/fireworks.svg',
      particles: [FestivalParticle.spark, FestivalParticle.confetti],
      particleColors: [_gold, _marigold, Color(0xFFF472B6)],
      bunting: BuntingKind.marigold,
      buntingColors: [_marigold, _gold],
    ),
    FestivalStyle(
      key: 'diwali',
      banner: [Color(0xFF7C2D12), Color(0xFFEA580C)],
      accent: Color(0xFFEA580C),
      illustration: '$_dir/diya.svg',
      particles: [FestivalParticle.spark, FestivalParticle.star],
      particleColors: [_gold, Color(0xFFF97316), Color(0xFFFDE68A)],
      bunting: BuntingKind.bulbs,
      buntingColors: [_gold, Color(0xFFF97316), Color(0xFFF472B6)],
      density: 18,
    ),
    FestivalStyle(
      key: 'guru_nanak_jayanti',
      banner: [Color(0xFF1E3A8A), Color(0xFFD97706)],
      accent: Color(0xFFD97706),
      illustration: '$_dir/diya.svg',
      particles: [FestivalParticle.spark, FestivalParticle.star],
      particleColors: [_gold, Color(0xFFFDE68A), Color(0xFF93C5FD)],
      bunting: BuntingKind.bulbs,
      buntingColors: [_gold, _white, Color(0xFFF59E0B)],
    ),
    FestivalStyle(
      key: 'christmas',
      banner: [Color(0xFF14532D), Color(0xFFB91C1C)],
      accent: Color(0xFFB91C1C),
      illustration: '$_dir/tree.svg',
      particles: [FestivalParticle.snow],
      particleColors: [_white, Color(0xFFDBEAFE), Color(0xFFE0F2FE)],
      bunting: BuntingKind.bulbs,
      buntingColors: [Color(0xFFDC2626), Color(0xFF22C55E), _gold, Color(0xFF3B82F6)],
      density: 22,
    ),
  ];

  /// The style for [key]; null when the key is unknown (then nothing is shown).
  static FestivalStyle? byKey(String? key) {
    if (key == null || key.isEmpty) return null;
    for (final style in all) {
      if (style.key == key) return style;
    }
    return null;
  }
}
