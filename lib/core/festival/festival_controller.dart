import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/festival/festival_catalog.dart';

/// Where the festival animation runs (set by the admin).
enum FestivalAnimation { everywhere, home, off }

/// The festival the admin switched on (Settings > App Theme > Festival theme).
@immutable
class FestivalInfo {
  final String key;
  final String name;
  final String greeting;
  final String message;
  final FestivalAnimation animation;

  /// Last day it shows (local date), or null for "until turned off".
  final DateTime? until;

  final FestivalStyle style;

  const FestivalInfo({
    required this.key,
    required this.name,
    required this.greeting,
    required this.message,
    required this.animation,
    required this.until,
    required this.style,
  });

  /// Reads the `festival` object of GET /api/app/theme. Null for "no festival",
  /// an unknown festival or anything malformed.
  static FestivalInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key']?.toString();
    final style = FestivalStyle.byKey(key);
    if (key == null || style == null) return null;
    String text(Object? v) => (v ?? '').toString().trim();
    final animation = switch (text(json['animation'])) {
      'home' => FestivalAnimation.home,
      'off' => FestivalAnimation.off,
      _ => FestivalAnimation.everywhere,
    };
    final untilText = text(json['until']);
    return FestivalInfo(
      key: key,
      name: text(json['name']),
      greeting: text(json['greeting']),
      message: text(json['message']),
      animation: animation,
      until: untilText.isEmpty ? null : DateTime.tryParse(untilText),
      style: style,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'name': name,
        'greeting': greeting,
        'message': message,
        'animation': animation.name,
        'until': until == null
            ? null
            : '${until!.year.toString().padLeft(4, '0')}-${until!.month.toString().padLeft(2, '0')}-${until!.day.toString().padLeft(2, '0')}',
      };

  /// Past its last day (checked on the phone too, so a saved festival ends on time
  /// even without internet).
  bool get isOver {
    final last = until;
    if (last == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return today.isAfter(DateTime(last.year, last.month, last.day));
  }

  @override
  bool operator ==(Object other) =>
      other is FestivalInfo &&
      other.key == key &&
      other.name == name &&
      other.greeting == greeting &&
      other.message == message &&
      other.animation == animation &&
      other.until == until;

  @override
  int get hashCode => Object.hash(key, name, greeting, message, animation, until);
}

/// Holds the active festival. Filled from the theme answer of the server
/// ([AppThemeController.refresh]) and saved, so the next start shows it at once.
/// Every failure means "no change"; no festival means the app looks exactly as before.
class FestivalController extends ChangeNotifier {
  FestivalController._();

  static final FestivalController instance = FestivalController._();

  static const String _prefsKey = 'app_festival_json';

  FestivalInfo? _info;

  /// The festival to show now, or null.
  FestivalInfo? get active {
    final info = _info;
    if (info == null || info.isOver) return null;
    return info;
  }

  Future<void> loadCached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      _info = raw == null ? null : FestivalInfo.fromJson(jsonDecode(raw));
    } catch (_) {
      _info = null;
    }
  }

  /// Applies the server's `festival` value (null = none) when it differs.
  Future<void> applyJson(Object? json) async {
    final next = FestivalInfo.fromJson(json);
    if (next == _info) return;
    _info = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (next == null) {
        await prefs.remove(_prefsKey);
      } else {
        await prefs.setString(_prefsKey, jsonEncode(next.toJson()));
      }
    } catch (_) {}
    notifyListeners();
  }
}
