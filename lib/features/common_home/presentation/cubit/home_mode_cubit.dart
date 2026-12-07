import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  const HomeModeState({
    this.config = const HomeConfig(),
    this.ready = false,
    this.fellBack = false,
  });

  /// The common home is shown.
  bool get useCommon => ready && config.isCommon && !fellBack;

  HomeModeState copyWith({HomeConfig? config, bool? ready, bool? fellBack}) => HomeModeState(
        config: config ?? this.config,
        ready: ready ?? this.ready,
        fellBack: fellBack ?? this.fellBack,
      );

  @override
  List<Object?> get props => [config, ready, fellBack];
}

/// Remote switch between the old Quick / Standard homes ("legacy") and the
/// common home ("common"). App-wide singleton.
///
/// Safe by default: no answer, a bad answer or an error all mean "legacy".
class HomeModeCubit extends Cubit<HomeModeState> {
  static const String _prefsKey = 'home_config_v1';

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
    if (saved != null && !isClosed) {
      emit(state.copyWith(config: saved, ready: true));
    }

    final fetch = _fetch();
    if (saved == null) {
      // First launch: wait a little for the server, then go on with legacy.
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
        _log.warnWithContext('Home config not loaded; keeping current', {'message': failure.message});
        if (!state.ready) emit(state.copyWith(ready: true));
      },
      (config) {
        _save(config);
        _log.infoWithContext('Home config loaded', {'home_mode': config.homeMode});
        emit(state.copyWith(config: config, ready: true));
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

  Future<void> _save(HomeConfig config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(config.toJson()));
    } catch (_) {
      // Not saved: the next launch asks the server again.
    }
  }
}
