import 'package:get_it/get_it.dart';
import 'package:taksh_e_commerce/features/common_home/data/datasources/common_catalog_remote_datasource.dart';
import 'package:taksh_e_commerce/features/common_home/data/repositories/common_catalog_repository_impl.dart';
import 'package:taksh_e_commerce/features/common_home/domain/repositories/common_catalog_repository.dart';
import 'package:taksh_e_commerce/features/common_home/domain/usecases/common_catalog_usecases.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/bloc/home_bloc.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/common_listing_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/common_search_cubit.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/cubit/home_mode_cubit.dart';

/// Common home (one dashboard for Quick and Standard) and its catalog screens.
void registerCommonHomeDependencies(GetIt getIt) {
  getIt.registerLazySingleton<CommonCatalogRemoteDataSource>(
    () => CommonCatalogRemoteDataSourceImpl(apiClient: getIt()),
  );
  getIt.registerLazySingleton<CommonCatalogRepository>(
    () => CommonCatalogRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  getIt.registerLazySingleton(() => GetHomeConfig(getIt()));
  getIt.registerLazySingleton(() => GetCommonDashboard(getIt()));
  getIt.registerLazySingleton(() => GetCommonCategories(getIt()));
  getIt.registerLazySingleton(() => GetCommonProducts(getIt()));
  getIt.registerLazySingleton(() => SearchCommonProducts(getIt()));
  getIt.registerLazySingleton(() => SearchCommonProductsByImage(getIt()));
  getIt.registerLazySingleton(() => ResolveCommonProduct(getIt()));

  // One switch for the whole app; screens get a fresh bloc each time.
  getIt.registerLazySingleton(() => HomeModeCubit(getHomeConfig: getIt()));
  getIt.registerFactory(() => HomeBloc(getCommonDashboard: getIt()));
  getIt.registerFactory(() => CommonListingCubit(getCommonProducts: getIt()));
  getIt.registerFactory(() => CommonSearchCubit(searchCommonProducts: getIt(), searchByImage: getIt()));
}
