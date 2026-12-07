import 'package:equatable/equatable.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  final CatalogLocation location;
  const HomeLoading(this.location);

  @override
  List<Object?> get props => [location];
}

class HomeLoaded extends HomeState {
  final CommonDashboard dashboard;
  final CatalogLocation location;

  /// A refresh is running; the content stays.
  final bool refreshing;

  const HomeLoaded(this.dashboard, this.location, {this.refreshing = false});

  @override
  List<Object?> get props => [dashboard, location, refreshing];
}

class HomeError extends HomeState {
  final String message;
  final CatalogLocation location;

  /// No connection (as opposed to the server failing).
  final bool isNetwork;

  const HomeError(this.message, this.location, {this.isNetwork = false});

  @override
  List<Object?> get props => [message, location, isNetwork];
}
