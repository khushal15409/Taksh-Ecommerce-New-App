import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

class CommonSearchState extends Equatable {
  final String keyword;
  final bool loading;
  final List<ProductModel> results;
  final String? error;
  final bool offline;

  const CommonSearchState({
    this.keyword = '',
    this.loading = false,
    this.results = const [],
    this.error,
    this.offline = false,
  });

  bool get searched => keyword.isNotEmpty && !loading;

  @override
  List<Object?> get props => [keyword, loading, results, error, offline];
}

/// Search of the common screens: Quick and Standard together, best match
/// first, each product in the version available at the location.
class CommonSearchCubit extends Cubit<CommonSearchState> {
  final SearchCommonProducts _search;
  int _request = 0;

  CommonSearchCubit({required SearchCommonProducts searchCommonProducts})
      : _search = searchCommonProducts,
        super(const CommonSearchState());

  Future<void> search(CatalogLocation location, String keyword) async {
    final text = keyword.trim();
    final request = ++_request;
    if (text.isEmpty) {
      emit(const CommonSearchState());
      return;
    }
    emit(CommonSearchState(keyword: text, loading: true, results: state.results));
    final result = await _search(location, text);
    if (isClosed || request != _request) return;
    result.fold(
      (f) => emit(CommonSearchState(keyword: text, error: f.message, offline: f is NetworkFailure)),
      (products) => emit(CommonSearchState(keyword: text, results: products)),
    );
  }
}
