import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/core/utils/logger/logger.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/bloc/home_event.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/bloc/home_state.dart';

export 'home_event.dart';
export 'home_state.dart';

/// The one state flow of the common home. Each product in the result is the
/// version (Quick or Standard) the server picked for the location sent.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetCommonDashboard _getDashboard;
  final _log = loggerWithContext({'feature': 'common_home', 'bloc': 'HomeBloc'});

  /// Increases with every request; an answer for an older one is dropped, so a
  /// fast address change never shows the products of the previous place.
  int _request = 0;
  CatalogLocation _location = CatalogLocation.none;

  HomeBloc({required GetCommonDashboard getCommonDashboard})
      : _getDashboard = getCommonDashboard,
        super(const HomeInitial()) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeRefreshRequested>(_onRefresh);
  }

  CatalogLocation get location => _location;

  Future<void> _onLoad(HomeLoadRequested event, Emitter<HomeState> emit) async {
    _location = event.location;
    final current = state;
    // Same place already on screen: refresh in place instead of a blank shimmer.
    if (current is HomeLoaded && current.location == event.location) {
      emit(HomeLoaded(current.dashboard, current.location, refreshing: true));
    } else {
      emit(HomeLoading(event.location));
    }
    await _fetch(event.location, emit);
  }

  Future<void> _onRefresh(HomeRefreshRequested event, Emitter<HomeState> emit) async {
    final current = state;
    if (current is HomeLoaded) {
      emit(HomeLoaded(current.dashboard, current.location, refreshing: true));
    } else {
      emit(HomeLoading(_location));
    }
    await _fetch(_location, emit);
  }

  Future<void> _fetch(CatalogLocation location, Emitter<HomeState> emit) async {
    final request = ++_request;
    _log.infoWithContext('Loading common home', {'has_location': location.hasCoordinates});
    final result = await _getDashboard(location);
    if (request != _request || emit.isDone) return;

    result.fold(
      (failure) {
        final previous = state;
        // Keep what is on screen when a refresh fails.
        if (previous is HomeLoaded && previous.location == location) {
          emit(HomeLoaded(previous.dashboard, previous.location));
          return;
        }
        emit(HomeError(failure.message, location, isNetwork: failure is NetworkFailure || failure is TimeoutFailure));
      },
      (dashboard) => emit(HomeLoaded(dashboard, location)),
    );
  }
}
