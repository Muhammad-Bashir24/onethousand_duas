import '../../../../core/utils/result.dart';
import '../entities/dua.dart';
import '../repositories/dua_repository.dart';

/// Searches the dua collection for entries matching [query].
class SearchDuas {
  const SearchDuas(this._repository);

  final DuaRepository _repository;

  Future<Result<List<Dua>>> call(String query) => _repository.searchDuas(query);
}
