import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/core/error/failures.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_dashboard.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/home_config.dart';
import 'package:taksh_e_commerce/features/common_home/domain/repositories/common_catalog_repository.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/bloc/home_bloc.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/common_listing_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/home_mode_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_home_sections.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/widgets/common_product_card.dart';
import 'package:taksh_e_commerce/features/home/data/models/dashboard_section_model.dart';
import 'package:taksh_e_commerce/features/home/data/models/product_model.dart';

Map<String, dynamic> _product(int id, {bool? quick, String? type}) => {
      'id': id,
      'name': 'Product $id',
      'price': 100,
      'original_price': 120,
      if (quick != null) 'is_express_30': quick,
      if (type != null) 'delivery_type': type,
      if (quick != null) 'delivery_label': quick ? 'Quick delivery' : 'Delivery in 2-4 days',
      'product_group_id': 500,
    };

CommonDashboard _dashboard(String tag) => CommonDashboard(
      locationValid: true,
      quickServiceable: true,
      quickRadiusKm: 10,
      sections: [
        DashboardSectionModel.fromJson({
          'key': tag,
          'content_type': 'products',
          'data': [_product(1, quick: true, type: '30_min')],
        }),
      ],
    );

/// Answers each call with the next queued future (so a test decides the order).
class _FakeRepo implements CommonCatalogRepository {
  final List<Completer<Either<Failure, CommonDashboard>>> dashboards = [];
  Either<Failure, HomeConfig> config = const Right(HomeConfig());
  final List<Either<Failure, CommonProductPage>> pages = [];
  int dashboardCalls = 0;

  @override
  ResultFuture<CommonDashboard> getDashboard(CatalogLocation location) => dashboards[dashboardCalls++].future;

  @override
  ResultFuture<HomeConfig> getHomeConfig() async => config;

  @override
  ResultFuture<CommonProductPage> getProducts(CatalogLocation location,
          {int? categoryId, int? vendorId, String? search, int page = 1, int limit = 20}) async =>
      pages.removeAt(0);

  @override
  ResultFuture<List<CommonCategory>> getCategories(CatalogLocation location) async => const Right([]);

  @override
  ResultFuture<List<ProductModel>> search(CatalogLocation location, String keyword, {int limit = 30}) async =>
      const Right([]);

  @override
  ResultFuture<ImageSearchResult> searchByImage(CatalogLocation location, String imagePath, {int limit = 30}) async =>
      const Right(ImageSearchResult(keyword: ''));

  @override
  ResultFuture<int?> resolveProduct(CatalogLocation location, int productId) async => const Right(null);
}

const _ahmedabad = CatalogLocation(latitude: 23.03, longitude: 72.58, pincode: '380015');
const _surat = CatalogLocation(latitude: 21.17, longitude: 72.83, pincode: '395003');

void main() {
  group('ProductModel delivery fields', () {
    test('parses the version the server picked', () {
      final quick = ProductModel.fromJson(_product(1, quick: true, type: '30_min'));
      expect(quick.isExpress30, isTrue);
      expect(quick.deliveryType, '30_min');
      expect(quick.deliveryLabel, 'Quick delivery');
      expect(quick.productGroupId, 500);
      expect(quick.isQuick, isTrue);

      final standard = ProductModel.fromJson(_product(2, quick: false, type: 'normal'));
      expect(standard.isQuick, isFalse);
      expect(isQuickBucket(standard), isFalse);
    });

    test('older payloads without the fields stay null (screen decides)', () {
      final old = ProductModel.fromJson(_product(3));
      expect(old.isExpress30, isNull);
      expect(old.deliveryType, isNull);
      expect(old.isQuick, isFalse);
    });

    test('delivery_type alone decides when is_express_30 is absent', () {
      expect(ProductModel.fromJson(_product(4, type: '30_min')).isQuick, isTrue);
    });
  });

  group('discount', () {
    test('percent off from MRP', () {
      final p = ProductModel.fromJson(_product(1, quick: true));
      expect(discountPercentOf(p), 17);
    });
  });

  group('homeSectionKindOf', () {
    DashboardSectionModel section(Map<String, dynamic> json) => DashboardSectionModel.fromJson(json);

    test('categories by content_type become category cards', () {
      final s = section({
        'key': 'Shop by Category',
        'content_type': 'categories',
        'data': [
          {'id': 1, 'name': 'Fruits'}
        ],
      });
      expect(s.contentType, 'categories');
      expect(homeSectionKindOf(s), HomeSectionKind.categoryCards);
    });

    test('the Categories section is the strip', () {
      final s = section({
        'key': 'Categories',
        'data': [
          {'id': 1, 'name': 'Fruits'}
        ],
      });
      expect(homeSectionKindOf(s), HomeSectionKind.categoryStrip);
    });

    test('banners by content_type', () {
      final s = section({
        'key': 'Summer sale',
        'content_type': 'banners',
        'data': [
          {'id': 1, 'title': 'Sale', 'image_url': 'https://x/y.png', 'position': 'top', 'redirect_type': 'none'}
        ],
      });
      expect(homeSectionKindOf(s), HomeSectionKind.banners);
    });

    test('logo and empty sections are hidden', () {
      expect(homeSectionKindOf(section({'key': 'Logo', 'data': {}})), HomeSectionKind.hidden);
      expect(homeSectionKindOf(section({'key': 'Trending', 'data': []})), HomeSectionKind.hidden);
    });

    test('services picked by the admin become a services row', () {
      final s = section({
        'key': 'Book a pro',
        'content_type': 'services',
        'data': [],
        'services': [
          {'id': 2, 'name': 'Electrician', 'slug': 'electrician', 'service_charge': 99},
          'not a service',
        ],
      });
      expect(s.sectionServices.map((e) => e.name), ['Electrician']);
      expect(s.products, isEmpty);
      expect(homeSectionKindOf(s), HomeSectionKind.services);
      expect(homeSectionKindOf(section({'key': 'X', 'content_type': 'services', 'data': []})), HomeSectionKind.hidden);
    });

    test('shops picked by the admin become a shops row', () {
      final s = section({
        'key': 'Top stores',
        'content_type': 'shops',
        'data': [],
        'shops': [
          {'id': 7, 'name': 'Relish', 'products_count': 9},
        ],
      });
      expect(s.sectionShops.single.id, 7);
      expect(homeSectionKindOf(s), HomeSectionKind.shops);
    });

    test('one row is a rail, more rows a grid', () {
      final data = [_product(1, quick: true), _product(2, quick: false)];
      expect(homeSectionKindOf(section({'key': 'Trending', 'data': data})), HomeSectionKind.productRail);
      expect(homeSectionKindOf(section({'key': 'Trending', 'rows': 2, 'data': data})), HomeSectionKind.productGrid);
    });
  });

  group('HomeConfig', () {
    test('anything but "common" means legacy', () {
      expect(HomeConfig.fromJson(const {}).isCommon, isFalse);
      expect(HomeConfig.fromJson(const {'home_mode': 'COMMON?'}).isCommon, isFalse);
      expect(HomeConfig.fromJson(const {'home_mode': 'common'}).isCommon, isTrue);
    });

    test('labels from the server, defaults when blank', () {
      final c = HomeConfig.fromJson(const {
        'home_mode': 'common',
        'delivery_labels': {'quick': 'In 30 min', 'standard': ' '},
      });
      expect(c.quickLabel, 'In 30 min');
      expect(c.standardLabel, 'Standard delivery');
      expect(HomeConfig.fromJson(c.toJson()), c);
    });
  });

  group('CatalogLocation', () {
    test('never sends the 000000 placeholder pincode', () {
      expect(const CatalogLocation(pincode: '000000').toQuery(), isEmpty);
      expect(_ahmedabad.toQuery(), {'latitude': 23.03, 'longitude': 72.58, 'pincode': '380015'});
    });
  });

  group('HomeBloc', () {
    late _FakeRepo repo;
    setUp(() => repo = _FakeRepo());

    blocTest<HomeBloc, HomeState>(
      'loads the dashboard for the location',
      build: () {
        repo.dashboards.add(Completer()..complete(Right(_dashboard('Trending'))));
        return HomeBloc(getCommonDashboard: GetCommonDashboard(repo));
      },
      act: (b) => b.add(const HomeLoadRequested(_ahmedabad)),
      expect: () => [
        const HomeLoading(_ahmedabad),
        HomeLoaded(_dashboard('Trending'), _ahmedabad),
      ],
    );

    test('an answer for an older address is dropped', () async {
      final first = Completer<Either<Failure, CommonDashboard>>();
      final second = Completer<Either<Failure, CommonDashboard>>();
      repo.dashboards.addAll([first, second]);
      final bloc = HomeBloc(getCommonDashboard: GetCommonDashboard(repo));
      final states = <HomeState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const HomeLoadRequested(_ahmedabad));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HomeLoadRequested(_surat));
      await Future<void>.delayed(Duration.zero);
      second.complete(Right(_dashboard('Surat')));
      await Future<void>.delayed(Duration.zero);
      first.complete(Right(_dashboard('Ahmedabad')));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final loaded = states.whereType<HomeLoaded>().toList();
      expect(loaded, hasLength(1));
      expect(loaded.single.location, _surat);
      expect(bloc.state, isA<HomeLoaded>().having((s) => s.location, 'location', _surat));
      await sub.cancel();
      await bloc.close();
    });

    blocTest<HomeBloc, HomeState>(
      'a failed refresh keeps what is on screen',
      build: () {
        repo.dashboards
          ..add(Completer()..complete(Right(_dashboard('Trending'))))
          ..add(Completer()..complete(const Left(ServerFailure('boom'))));
        return HomeBloc(getCommonDashboard: GetCommonDashboard(repo));
      },
      act: (b) async {
        b.add(const HomeLoadRequested(_ahmedabad));
        await Future<void>.delayed(Duration.zero);
        b.add(const HomeRefreshRequested());
      },
      skip: 2,
      expect: () => [
        HomeLoaded(_dashboard('Trending'), _ahmedabad, refreshing: true),
        HomeLoaded(_dashboard('Trending'), _ahmedabad),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'no connection is reported as offline',
      build: () {
        repo.dashboards.add(Completer()..complete(const Left(NetworkFailure())));
        return HomeBloc(getCommonDashboard: GetCommonDashboard(repo));
      },
      act: (b) => b.add(const HomeLoadRequested(_ahmedabad)),
      skip: 1,
      expect: () => [isA<HomeError>().having((s) => s.isNetwork, 'isNetwork', isTrue)],
    );
  });

  group('HomeModeCubit', () {
    test('first launch: server says common', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = _FakeRepo()..config = const Right(HomeConfig(homeMode: HomeConfig.common));
      final cubit = HomeModeCubit(getHomeConfig: GetHomeConfig(repo));
      await cubit.load();
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.useCommon, isTrue);
      await cubit.close();
    });

    test('server says legacy: still the one common dashboard', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = _FakeRepo()..config = const Right(HomeConfig(homeMode: HomeConfig.legacy));
      final cubit = HomeModeCubit(getHomeConfig: GetHomeConfig(repo));
      await cubit.load();
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.useCommon, isTrue);
      await cubit.close();
    });

    test('server error with nothing saved: common (the home falls back itself if needed)', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = _FakeRepo()..config = const Left(ServerFailure());
      final cubit = HomeModeCubit(getHomeConfig: GetHomeConfig(repo));
      await cubit.load();
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.useCommon, isTrue);
      await cubit.close();
    });

    test('server without the common API (404): old home, remembered for the next launch', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = _FakeRepo()..config = const Left(NotFoundFailure());
      final cubit = HomeModeCubit(getHomeConfig: GetHomeConfig(repo));
      await cubit.load();
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.useCommon, isFalse);
      await cubit.close();

      // Next launch, offline: the saved answer is used.
      final offline = _FakeRepo()..config = const Left(NetworkFailure());
      final next = HomeModeCubit(getHomeConfig: GetHomeConfig(offline));
      await next.load();
      expect(next.state.useCommon, isFalse);
      await next.close();
    });

    test('saved copy is used, and falling back turns the common home off', () async {
      SharedPreferences.setMockInitialValues({
        'home_config_v1': '{"home_mode":"common","quick_radius_km":10,"delivery_labels":{"quick":"Q","standard":"S"}}',
      });
      final repo = _FakeRepo()..config = const Left(NetworkFailure());
      final cubit = HomeModeCubit(getHomeConfig: GetHomeConfig(repo));
      await cubit.load();
      expect(cubit.state.useCommon, isTrue);
      cubit.fallBackToLegacy('test');
      expect(cubit.state.useCommon, isFalse);
      await cubit.close();
    });
  });

  group('CommonListingCubit', () {
    test('pages are appended without listing a product twice', () async {
      final repo = _FakeRepo()
        ..pages.addAll([
          Right(CommonProductPage(
            products: [ProductModel.fromJson(_product(1, quick: true)), ProductModel.fromJson(_product(2, quick: false))],
            currentPage: 1,
            lastPage: 2,
            total: 3,
          )),
          Right(CommonProductPage(
            products: [ProductModel.fromJson(_product(2, quick: false)), ProductModel.fromJson(_product(3, quick: false))],
            currentPage: 2,
            lastPage: 2,
            total: 3,
          )),
        ]);
      final cubit = CommonListingCubit(getCommonProducts: GetCommonProducts(repo));
      await cubit.load(_ahmedabad, categoryId: 7);
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.products.map((p) => p.id), [1, 2, 3]);
      expect(cubit.state.hasMore, isFalse);
      await cubit.close();
    });
  });
}
