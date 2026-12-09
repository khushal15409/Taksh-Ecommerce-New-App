import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/festival/festival_controller.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';

/// Every brand colour of the app for one theme.
///
/// The admin picks the theme on Settings > App Theme; only its key ("green",
/// "orange", "blue", "purple") comes from the server, the colours live here,
/// so a bad server value can never give unreadable colours.
///
/// [HomeDesign] and [AppColors] read their brand colours from
/// [AppThemeController.palette], so every screen follows the theme. The
/// [green] palette holds exactly the colours the app always had.
@immutable
class AppPalette {
  final String key;

  // HomeDesign tokens.
  final Color primary; // HomeDesign.brandGreen
  final Color primaryDark; // HomeDesign.brandGreenDark
  final Color primarySoft; // HomeDesign.brandGreenSoft
  final Color accent; // HomeDesign.orange (offer / shop / call to action)
  final Color accentDark; // HomeDesign.orangeDark
  final Color heroInk;
  final Color searchBorder;
  final Color quickTagBg;
  final Color quickTagInk;
  final List<Color> servicesTile;
  final List<Color> shopTile;
  final List<Color> promoBanner;

  // AppColors tokens (older screens).
  final Color legacyPrimary; // AppColors.primaryOrange
  final Color legacyPrimaryDark;
  final Color legacyPrimaryLight;
  final Color legacySecondary; // AppColors.secondaryGreen
  final Color legacySecondaryDark;
  final Color legacySecondaryLight;

  /// Lighter start of the add-to-cart / call-to-action gradient.
  final Color ctaLight;

  /// Darker start of the page-header gradient (ends in [legacyPrimary]).
  final Color headerStart;

  /// App-wide page backdrop: the original image for green, else this wash.
  final bool useBackgroundImage;
  final List<Color> pageWash;

  const AppPalette({
    required this.key,
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.accent,
    required this.accentDark,
    required this.heroInk,
    required this.searchBorder,
    required this.quickTagBg,
    required this.quickTagInk,
    required this.servicesTile,
    required this.shopTile,
    required this.promoBanner,
    required this.legacyPrimary,
    required this.legacyPrimaryDark,
    required this.legacyPrimaryLight,
    required this.legacySecondary,
    required this.legacySecondaryDark,
    required this.legacySecondaryLight,
    required this.ctaLight,
    required this.headerStart,
    required this.useBackgroundImage,
    required this.pageWash,
  });

  /// Theme 1 – Fresh Green: the app's original colours, unchanged.
  static const AppPalette green = AppPalette(
    key: 'green',
    primary: Color(0xFF0E7A32),
    primaryDark: Color(0xFF075A22),
    primarySoft: Color(0xFFE4F8E5),
    accent: Color(0xFFFB7208),
    accentDark: Color(0xFFD82900),
    heroInk: Color(0xFF0F2A17),
    searchBorder: Color(0xFFCDE8D3),
    quickTagBg: Color(0xFFE3F6E8),
    quickTagInk: Color(0xFF0B6B38),
    servicesTile: [Color(0xFFEAF9E5), Color(0xFFD9F2CF)],
    shopTile: [Color(0xFFFEF2E1), Color(0xFFFFE0B5)],
    promoBanner: [Color(0xFFF3FBEA), Color(0xFFDDF2C9)],
    legacyPrimary: Color(0xFFF97316),
    legacyPrimaryDark: Color(0xFFEA580C),
    legacyPrimaryLight: Color(0xFFFB923C),
    legacySecondary: Color(0xFF2F7A4B),
    legacySecondaryDark: Color(0xFF2D5A3D),
    legacySecondaryLight: Color(0xFF6FB383),
    ctaLight: Color(0xFF43A047),
    headerStart: Color(0xFFE8431C),
    useBackgroundImage: true,
    pageWash: [Color(0xFFF3F9F5), Color(0xFFFFFFFF)],
  );

  /// Theme 2 – Warm Orange.
  static const AppPalette orange = AppPalette(
    key: 'orange',
    primary: Color(0xFFF4511E),
    primaryDark: Color(0xFFC62F0B),
    primarySoft: Color(0xFFFFEADF),
    accent: Color(0xFFE53935),
    accentDark: Color(0xFFB71C1C),
    heroInk: Color(0xFF3A1608),
    searchBorder: Color(0xFFFFD3BF),
    quickTagBg: Color(0xFFFFEDE3),
    quickTagInk: Color(0xFFC2410C),
    servicesTile: [Color(0xFFFFF1E8), Color(0xFFFFDCC7)],
    shopTile: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
    promoBanner: [Color(0xFFFFF4EC), Color(0xFFFFE0CC)],
    legacyPrimary: Color(0xFFF4511E),
    legacyPrimaryDark: Color(0xFFC62F0B),
    legacyPrimaryLight: Color(0xFFFF8A65),
    legacySecondary: Color(0xFFE64A19),
    legacySecondaryDark: Color(0xFFBF360C),
    legacySecondaryLight: Color(0xFFFF8A65),
    ctaLight: Color(0xFFFF7043),
    headerStart: Color(0xFFC62F0B),
    useBackgroundImage: false,
    pageWash: [Color(0xFFFFF3EC), Color(0xFFFFFBF8)],
  );

  /// Theme 3 – Sky Blue.
  static const AppPalette blue = AppPalette(
    key: 'blue',
    primary: Color(0xFF1E4FD8),
    primaryDark: Color(0xFF1238A8),
    primarySoft: Color(0xFFE3EDFD),
    accent: Color(0xFFFB7208),
    accentDark: Color(0xFFD82900),
    heroInk: Color(0xFF0F1F45),
    searchBorder: Color(0xFFC9DAF7),
    quickTagBg: Color(0xFFE5EEFD),
    quickTagInk: Color(0xFF1E40AF),
    servicesTile: [Color(0xFFE9F2FE), Color(0xFFD3E4FB)],
    shopTile: [Color(0xFFFFF0E6), Color(0xFFFFDCC2)],
    promoBanner: [Color(0xFFEEF5FF), Color(0xFFD6E6FC)],
    legacyPrimary: Color(0xFF1E4FD8),
    legacyPrimaryDark: Color(0xFF1238A8),
    legacyPrimaryLight: Color(0xFF4F9BEA),
    legacySecondary: Color(0xFF1E4FD8),
    legacySecondaryDark: Color(0xFF1238A8),
    legacySecondaryLight: Color(0xFF4F9BEA),
    ctaLight: Color(0xFF3B6FE8),
    headerStart: Color(0xFF1238A8),
    useBackgroundImage: false,
    pageWash: [Color(0xFFEEF4FE), Color(0xFFFAFCFF)],
  );

  /// Theme 4 – Lavender Purple.
  static const AppPalette purple = AppPalette(
    key: 'purple',
    primary: Color(0xFF6A1B9A),
    primaryDark: Color(0xFF4A0E72),
    primarySoft: Color(0xFFF3E5FA),
    accent: Color(0xFFC026D3),
    accentDark: Color(0xFF9C1AA8),
    heroInk: Color(0xFF2A0B3D),
    searchBorder: Color(0xFFE3C8F2),
    quickTagBg: Color(0xFFF4E7FB),
    quickTagInk: Color(0xFF6B21A8),
    servicesTile: [Color(0xFFF5EAFB), Color(0xFFE8D3F5)],
    shopTile: [Color(0xFFFBE9F7), Color(0xFFF6D1EE)],
    promoBanner: [Color(0xFFF8EEFD), Color(0xFFEAD7F7)],
    legacyPrimary: Color(0xFF6A1B9A),
    legacyPrimaryDark: Color(0xFF4A0E72),
    legacyPrimaryLight: Color(0xFFB04BD9),
    legacySecondary: Color(0xFF6A1B9A),
    legacySecondaryDark: Color(0xFF4A0E72),
    legacySecondaryLight: Color(0xFFB04BD9),
    ctaLight: Color(0xFF8E3BC0),
    headerStart: Color(0xFF4A0E72),
    useBackgroundImage: false,
    pageWash: [Color(0xFFF7F0FC), Color(0xFFFDFAFF)],
  );

  static const List<AppPalette> all = [green, orange, blue, purple];

  /// The palette for [key]; anything unknown is [green].
  static AppPalette byKey(String? key) =>
      all.firstWhere((p) => p.key == key, orElse: () => green);
}

/// Holds the active [AppPalette] and keeps it in step with the admin's choice.
///
/// - [loadCached] (before `runApp`) applies the last known theme instantly, so
///   the app never flashes the wrong colours.
/// - [refresh] asks GET /api/app/theme at start-up and whenever the app comes
///   back to the front; a new theme is saved and applied straight away
///   ([ThemeRebuildScope] repaints every screen).
/// Any failure keeps the current theme, so a network problem changes nothing.
class AppThemeController extends ChangeNotifier with WidgetsBindingObserver {
  AppThemeController._();

  static final AppThemeController instance = AppThemeController._();

  static const String _prefsKey = 'app_theme_key';

  AppPalette _palette = AppPalette.green;
  bool _observing = false;
  bool _refreshing = false;

  /// The active palette (read by [HomeDesign] and [AppColors]).
  static AppPalette get palette => instance._palette;

  String get key => _palette.key;

  Future<void> loadCached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _palette = AppPalette.byKey(prefs.getString(_prefsKey));
    } catch (_) {
      _palette = AppPalette.green;
    }
  }

  /// Ask the server for the theme; call once DI is ready.
  Future<void> refresh() async {
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(this);
    }
    if (_refreshing) return;
    _refreshing = true;
    try {
      final response = await getIt<ApiClient>().get(ApiConstants.appTheme);
      final body = response.data;
      if (body is Map && body['success'] == true && body['data'] is Map) {
        final data = body['data'] as Map;
        final key = data['theme']?.toString();
        if (key != null) await apply(key);
        // Festival look on top of the theme (null / absent = none). An older
        // server without it sends nothing, which also means none.
        await FestivalController.instance.applyJson(data['festival']);
      }
    } catch (_) {
      // Keep the current theme.
    } finally {
      _refreshing = false;
    }
  }

  /// Switch to [key] (unknown keys mean green), save it and repaint.
  Future<void> apply(String key) async {
    final next = AppPalette.byKey(key);
    if (next.key == _palette.key) return;
    _palette = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, next.key);
    } catch (_) {}
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }
}

/// Repaints the whole widget tree below it when the theme changes.
///
/// Most screens read colours straight from [HomeDesign] / [AppColors] (not
/// from `Theme.of`), so they would not notice a new palette by themselves;
/// this marks every element below for rebuild once, keeping all state
/// (navigation, scroll, forms) as it is.
class ThemeRebuildScope extends StatefulWidget {
  final Widget child;

  const ThemeRebuildScope({super.key, required this.child});

  @override
  State<ThemeRebuildScope> createState() => _ThemeRebuildScopeState();
}

class _ThemeRebuildScopeState extends State<ThemeRebuildScope> {
  @override
  void initState() {
    super.initState();
    AppThemeController.instance.addListener(_onTheme);
  }

  @override
  void dispose() {
    AppThemeController.instance.removeListener(_onTheme);
    super.dispose();
  }

  void _onTheme() {
    if (!mounted) return;
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
