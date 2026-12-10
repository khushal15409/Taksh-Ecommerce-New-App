import 'package:equatable/equatable.dart';
import 'package:taksh_e_commerce/features/home/data/models/dashboard_section_model.dart';

/// The common home: sections in the server's order. Every product in it is
/// already the version (Quick or Standard) the customer can get here.
class CommonDashboard extends Equatable {
  final bool locationValid;

  /// A Quick seller is within the radius of the location sent.
  final bool quickServiceable;
  final int quickRadiusKm;
  final List<DashboardSectionModel> sections;

  const CommonDashboard({
    required this.locationValid,
    required this.quickServiceable,
    required this.quickRadiusKm,
    required this.sections,
  });

  /// True when no section has anything to show. Services / shops sections carry
  /// their items in their own lists (their `data` is empty on purpose).
  bool get isEmpty => sections.every((s) =>
      s.key == 'Logo' || (s.data.isEmpty && s.sectionServices.isEmpty && s.sectionShops.isEmpty));

  @override
  List<Object?> get props => [locationValid, quickServiceable, quickRadiusKm, sections];
}
