import '../../../../core/utils/result.dart';
import '../entities/dua.dart';

/// Contract for accessing and querying the dua collection and favourites state.
abstract interface class DuaRepository {
  /// Returns the complete collection of duas.
  Future<Result<List<Dua>>> getAllDuas();

  /// Returns the dua matching [id], or `null` if no match exists.
  Future<Result<Dua?>> getDuaById(String id);

  /// Searches duas matching [query] across text, transliteration, reference, category, and tags.
  Future<Result<List<Dua>>> searchDuas(String query);

  /// Returns the IDs of duas currently marked as favourites.
  Future<Result<Set<String>>> getFavouriteDuaIds();

  /// Toggles the favourite state for [duaId].
  Future<Result<void>> toggleFavourite(String duaId);
}
