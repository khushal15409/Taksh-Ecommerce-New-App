import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/core/utils/logger/logger.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/home_config.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';

class HomeModeState extends Equatable {
  /// What the server last said (or the copy saved on the phone).
  final HomeConfig config;

  /// False until the saved copy (or, on a first launch, the server) was read:
  /// the home waits so it never opens one home and then swaps to the other.
  final bool ready;

  /// The common home failed this session: the old home is used until restart.
  final bool fellBack;

  /// The server has the common catalog API. False only when it answered 404
  /// (an admin without it, e.g. before it is deployed there).
  final bool commonAvailable;

  const HomeModeState({
    this.config = const HomeConfig(),
    this.ready = false,
    this.fellBack = false,
    this.commonAvailable = true,
  });

  /// The common home is shown. The app has one dashboard: it is used whatever
  /// `home_mode` the server sends. The old Quick / Standard home is only a
  /// safety net, for a server without the common API or one that keeps failing.
  bool get useCommon => ready && commonAvailable && !fellBack;

  HomeModeState copyWith({HomeConfig? config, bool? ready, bool? fellBack, bool? commonAvailable}) => HomeModeState(
        config: config ?? this.config,
        ready: ready ?? this.ready,
        fellBack: fellBack ?? this.fellBack,
        commonAvailable: commonAvailable ?? this.commonAvailable,
      );

  @override
  List<Object?> get props => [config, ready, fellBack, commonAvailable];
}

/// Decides between the common home (the app's one dashboard) and the old
/// Quick / Standard homes, which are kept only as a fallback. App-wide singleton.
///
/// - The server answers /app/home-config (any home_mode): common home.
/// - The server answers 404 (no common API there): old home.
/// - No connection or another error: the last known answer, else common home
///   (which itself falls back to the old home if its API keeps failing).
class HomeModeCubit extends Cubit<HomeModeState> {
  static const String _prefsKey = 'home_config_v1';
  static const String _availableKey = 'home_common_available_v1';

  /// A first launch (nothing saved) waits this long for the server.
  static const Duration firstLaunchWait = Duration(seconds: 4);

  final GetHomeConfig _getHomeConfig;
  final _log = loggerWithContext({'feature': 'common_home', 'cubit': 'HomeModeCubit'});
  Future<void>? _loading;

  HomeModeCubit({required GetHomeConfig getHomeConfig})
      : _getHomeConfig = getHomeConfig,
        super(const HomeModeState());

  /// Reads the saved config, then refreshes it from the server. Safe to call
  /// many times: one load runs at a time.
  Future<void> load() => _loading ??= _load().whenComplete(() => _loading = null);

  Future<void> _load() async {
    final saved = await _readSaved();
    final savedAvailable = await _readAvailable();
    if (saved != null && !isClosed) {
      emit(state.copyWith(config: saved, ready: true, commonAvailable: savedAvailable ?? true));
    } else if (savedAvailable == false && !isClosed) {
      emit(state.copyWith(ready: true, commonAvailable: false));
    }

    final fetch = _fetch();
    if (saved == null && savedAvailable == null) {
      // First launch: wait a little for the server, then go on with the common home.
      await fetch.timeout(firstLaunchWait, onTimeout: () {});
      if (!isClosed && !state.ready) emit(state.copyWith(ready: true));
    }
    await fetch;
  }

  Future<void> _fetch() async {
    final result = await _getHomeConfig();
    if (isClosed) return;
    result.fold(
      (failure) {
        if (failure is NotFoundFailure) {
          _log.warnWithContext('Server has no common catalog API; using the old home', {'message': failure.message});
          _saveAvailable(false);
          emit(state.copyWith(ready: true, commonAvailable: false));
          return;
        }
        _log.warnWithContext('Home config not loaded; keeping current', {'message': failure.message});
        if (!state.ready) emit(state.copyWith(ready: true));
      },
      (config) {
        _save(config);
        _saveAvailable(true);
        _log.infoWithContext('Home config loaded', {'home_mode': config.homeMode});
        emit(state.copyWith(config: config, ready: true, commonAvailable: true));
      },
    );
  }

  /// The common home could not be shown (server error): use the old home for
  /// the rest of this session instead of leaving the customer on an error.
  void fallBackToLegacy(String reason) {
    if (state.fellBack || isClosed) return;
    _log.warnWithContext('Falling back to the legacy home', {'reason': reason});
    emit(state.copyWith(fellBack: true));
  }

  Future<HomeConfig?> _readSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return null;
      return HomeConfig.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return null;
    }
  }

  Future<bool?> _readAvailable() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_availableKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveAvailable(bool available) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_availableKey, available);
    } catch (_) {
      // Not saved: the next launch asks the server again.
    }
  }

  Future<void> _save(HomeConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(config.toJson()));
    } catch (_) {
      // Not saved: the next launch asks the server again.
    }
  }
}
