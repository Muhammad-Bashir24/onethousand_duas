import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../data/datasources/dua_local_data_source.dart';
import '../../data/repositories/dua_repository_impl.dart';
import '../../domain/repositories/dua_repository.dart';
import '../../domain/usecases/get_all_duas.dart';
import '../../domain/usecases/get_dua_by_id.dart';
import '../../domain/usecases/search_duas.dart';

/// Provides [SharedPreferences], overridden in `main()` and tests when persistence is enabled.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// Provides the Flutter [AssetBundle] for dependency injection and testing overrides.
final assetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

/// Provides the local JSON data source for duas.
final duaLocalDataSourceProvider = Provider<DuaLocalDataSource>((ref) {
  return AssetDuaLocalDataSource(
    assetBundle: ref.watch(assetBundleProvider),
    assetPath: AppConstants.duasAssetPath,
  );
});

/// Provides the [DuaRepository] implementation backed by the local data source.
final duaRepositoryProvider = Provider<DuaRepository>((ref) {
  return DuaRepositoryImpl(
    localDataSource: ref.watch(duaLocalDataSourceProvider),
    sharedPreferences: ref.watch(sharedPreferencesProvider),
  );
});

/// Provides the [GetAllDuas] use case.
final getAllDuasUseCaseProvider = Provider<GetAllDuas>((ref) {
  return GetAllDuas(ref.watch(duaRepositoryProvider));
});

/// Provides the [GetDuaById] use case.
final getDuaByIdUseCaseProvider = Provider<GetDuaById>((ref) {
  return GetDuaById(ref.watch(duaRepositoryProvider));
});

/// Provides the [SearchDuas] use case.
final searchDuasUseCaseProvider = Provider<SearchDuas>((ref) {
  return SearchDuas(ref.watch(duaRepositoryProvider));
});
