import 'package:equatable/equatable.dart';

/// Which home the app shows, sent by GET /app/home-config.
class HomeConfig extends Equatable {
  static const String legacy = 'legacy';
  static const String common = 'common';

  /// `legacy` (separate Quick / Standard homes) or `common` (one home).
  final String homeMode;
  final int quickRadiusKm;

  /// Tags the product cards show for each version (admin wording).
  final String quickLabel;
  final String standardLabel;

  const HomeConfig({
    this.homeMode = legacy,
    this.quickRadiusKm = 10,
    this.quickLabel = 'Quick delivery',
    this.standardLabel = 'Standard delivery',
  });

  bool get isCommon => homeMode == common;

  factory HomeConfig.fromJson(Map<String, dynamic> json) {
    final labels = json['delivery_labels'] is Map
        ? Map<String, dynamic>.from(json['delivery_labels'] as Map)
        : const <String, dynamic>{};
    String text(dynamic v, String fallback) {
      final s = v?.toString().trim() ?? '';
      return s.isEmpty ? fallback : s;
    }

    final mode = json['home_mode']?.toString();
    return HomeConfig(
      // Anything unknown means the old home: a bad value never changes the app.
      homeMode: mode == common ? common : legacy,
      quickRadiusKm: (json['quick_radius_km'] as num?)?.toInt() ?? 10,
      quickLabel: text(labels['quick'], 'Quick delivery'),
      standardLabel: text(labels['standard'], 'Standard delivery'),
    );
  }

  Map<String, dynamic> toJson() => {
        'home_mode': homeMode,
        'quick_radius_km': quickRadiusKm,
        'delivery_labels': {'quick': quickLabel, 'standard': standardLabel},
      };

  @override
  List<Object?> get props => [homeMode, quickRadiusKm, quickLabel, standardLabel];
}
