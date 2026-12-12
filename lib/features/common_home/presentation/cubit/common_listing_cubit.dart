import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

class CommonListingState extends Equatable {
  final List<ProductModel> products;
  final int page;
  final bool hasMore;
  final bool loading;
  final bool loadingMore;
  final String? error;
  final bool offline;

  const CommonListingState({
    this.products = const [],
    this.page = 0,
    this.hasMore = false,
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.offline = false,
  });

  CommonListingState copyWith({
    List<ProductModel>? products,
    int? page,
    bool? hasMore,
    bool? loading,
    bool? loadingMore,
    String? error,
    bool clearError = false,
    bool? offline,
  }) =>
      CommonListingState(
        products: products ?? this.products,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        error: clearError ? null : (error ?? this.error),
        offline: offline ?? this.offline,
      );

  @override
  List<Object?> get props => [products, page, hasMore, loading, loadingMore, error, offline];
}

/// Paginated common listing (a category, or a shop's products). Each product
/// is the version the server picked for the location.
class CommonListingCubit extends Cubit<CommonListingState> {
  static const int pageSize = 20;

  final GetCommonProducts _getProducts;
  CatalogLocation _location = CatalogLocation.none;
  int? _categoryId;
  int? _vendorId;
  String? _search;
  int _request = 0;

  CommonListingCubit({required GetCommonProducts getCommonProducts})
      : _getProducts = getCommonProducts,
        super(const CommonListingState());

  Future<void> load(CatalogLocation location, {int? categoryId, int? vendorId, String? search}) async {
    _location = location;
    _categoryId = categoryId;
    _vendorId = vendorId;
    _search = search;
    final request = ++_request;
    emit(const CommonListingState(loading: true));
    final result = await _getProducts(location,
        categoryId: categoryId, vendorId: vendorId, search: search, limit: pageSize);
    if (isClosed || request != _request) return;
    result.fold(
      (f) => emit(CommonListingState(error: f.message, offline: f is NetworkFailure)),
      (page) => emit(CommonListingState(products: page.products, page: page.currentPage, hasMore: page.hasMore)),
    );
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final request = _request;
    emit(state.copyWith(loadingMore: true));
    final result = await _getProducts(_location,
        categoryId: _categoryId, vendorId: _vendorId, search: _search, page: state.page + 1, limit: pageSize);
    if (isClosed || request != _request) return;
    result.fold(
      (f) => emit(state.copyWith(loadingMore: false)),
      (page) {
        // A product can move between pages while scrolling; never list it twice.
        final seen = state.products.map((p) => p.id).toSet();
        emit(state.copyWith(
          products: [...state.products, ...page.products.where((p) => seen.add(p.id))],
          page: page.currentPage,
          hasMore: page.hasMore,
          loadingMore: false,
        ));
      },
    );
  }
}
