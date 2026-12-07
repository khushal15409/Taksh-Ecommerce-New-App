import 'package:equatable/equatable.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Load the common home for [location] (first open, or the address changed).
class HomeLoadRequested extends HomeEvent {
  final CatalogLocation location;
  const HomeLoadRequested(this.location);

  @override
  List<Object?> get props => [location];
}

/// Pull to refresh: same location, the current content stays on screen.
class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}
