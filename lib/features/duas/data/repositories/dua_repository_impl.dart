import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/dua.dart';
import '../../domain/repositories/dua_repository.dart';
import '../datasources/dua_local_data_source.dart';

/// Repository implementation backed by [DuaLocalDataSource] with in-memory caching
/// and optional [SharedPreferences] persistence for favourite dua IDs.
class DuaRepositoryImpl implements DuaRepository {
  DuaRepositoryImpl({
    required this._localDataSource,
    this._sharedPreferences,
  });

  static const String _favouritesKey = 'favourite_dua_ids';

  final DuaLocalDataSource _localDataSource;
  final SharedPreferences? _sharedPreferences;

  List<Dua>? _cachedDuas;
  Set<String>? _favouriteIds;

  @override
  Future<Result<List<Dua>>> getAllDuas() async {
    try {
      final duas = await _loadAndCache();
      return Success(duas);
    } on AppException catch (error) {
      return Err(Failure(error.message, cause: error.cause));
    } catch (error) {
      return Err(Failure('Unexpected error loading duas.', cause: error));
    }
  }

  @override
  Future<Result<Dua?>> getDuaById(String id) async {
    final result = await getAllDuas();
    return switch (result) {
      Success(:final value) => Success(_findById(value, id)),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<List<Dua>>> searchDuas(String query) async {
    final result = await getAllDuas();
    if (result case Err(:final failure)) {
      return Err(failure);
    }

    final duas = (result as Success<List<Dua>>).value;
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return Success(duas);
    }

    final matches = duas
        .where((dua) => _matchesQuery(dua, normalizedQuery))
        .toList(growable: false);
    return Success(matches);
  }

  @override
  Future<Result<Set<String>>> getFavouriteDuaIds() async {
    final ids = _loadFavourites();
    return Success(Set.unmodifiable(ids));
  }

  @override
  Future<Result<void>> toggleFavourite(String duaId) async {
    final ids = _loadFavourites();
    if (!ids.remove(duaId)) {
      ids.add(duaId);
    }
    await _sharedPreferences?.setStringList(_favouritesKey, ids.toList(growable: false));
    return const Success(null);
  }

  Set<String> _loadFavourites() {
    final cached = _favouriteIds;
    if (cached != null) return cached;

    final stored = _sharedPreferences?.getStringList(_favouritesKey) ?? const [];
    final loaded = stored.toSet();
    _favouriteIds = loaded;
    return loaded;
  }

  Future<List<Dua>> _loadAndCache() async {
    final cached = _cachedDuas;
    if (cached != null) return cached;

    final models = await _localDataSource.loadDuas();
    final entities = models.map((model) => model.toEntity()).toList(growable: false);
    _cachedDuas = entities;
    return entities;
  }

  Dua? _findById(List<Dua> duas, String id) {
    for (final dua in duas) {
      if (dua.id == id) return dua;
    }
    return null;
  }

  bool _matchesQuery(Dua dua, String normalizedQuery) {
    return (dua.title?.toLowerCase().contains(normalizedQuery) ?? false) ||
        dua.arabic.toLowerCase().contains(normalizedQuery) ||
        dua.translation.toLowerCase().contains(normalizedQuery) ||
        (dua.transliteration?.toLowerCase().contains(normalizedQuery) ?? false) ||
        (dua.reference?.toLowerCase().contains(normalizedQuery) ?? false) ||
        (dua.category?.toLowerCase().contains(normalizedQuery) ?? false) ||
        dua.tags.any((tag) => tag.toLowerCase().contains(normalizedQuery));
  }
}
