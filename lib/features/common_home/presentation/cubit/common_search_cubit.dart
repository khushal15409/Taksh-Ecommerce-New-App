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

  /// The results come from a photo (image search), not typed words.
  final bool byImage;

  /// What the photo shows, as the server read it (image search only).
  final String? detected;

  /// Image search found no product in the photo.
  final bool noProductInImage;

  const CommonSearchState({
    this.keyword = '',
    this.loading = false,
    this.results = const [],
    this.error,
    this.offline = false,
    this.byImage = false,
    this.detected,
    this.noProductInImage = false,
  });

  bool get searched => keyword.isNotEmpty && !loading;

  /// Something was asked (words or a photo), so the empty prompt is not shown.
  bool get active => keyword.isNotEmpty || byImage;

  @override
  List<Object?> get props => [keyword, loading, results, error, offline, byImage, detected, noProductInImage];
}

/// Search of the common screens: Quick and Standard together, best match
/// first, each product in the version available at the location.
class CommonSearchCubit extends Cubit<CommonSearchState> {
  final SearchCommonProducts _search;
  final SearchCommonProductsByImage? _searchByImage;
  int _request = 0;

  CommonSearchCubit({
    required SearchCommonProducts searchCommonProducts,
    SearchCommonProductsByImage? searchByImage,
  })  : _search = searchCommonProducts,
        _searchByImage = searchByImage,
        super(const CommonSearchState());

  /// Products that look like the photo at [imagePath]. A newer typed search
  /// (or photo) wins over this one, as with typed searches.
  Future<void> searchImage(CatalogLocation location, String imagePath) async {
    final searchByImage = _searchByImage;
    if (searchByImage == null) return;
    final request = ++_request;
    emit(const CommonSearchState(byImage: true, loading: true));
    final result = await searchByImage(location, imagePath);
    if (isClosed || request != _request) return;
    result.fold(
      (f) => emit(CommonSearchState(byImage: true, error: f.message, offline: f is NetworkFailure)),
      (found) => emit(CommonSearchState(
        byImage: true,
        keyword: found.keyword,
        detected: found.detected,
        results: found.products,
        noProductInImage: found.keyword.isEmpty,
      )),
    );
  }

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
