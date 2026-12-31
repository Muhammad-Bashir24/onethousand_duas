import '../../../../core/utils/result.dart';
import '../entities/dua.dart';
import '../repositories/dua_repository.dart';

/// Retrieves a single dua by its unique [id].
class GetDuaById {
  const GetDuaById(this._repository);

  final DuaRepository _repository;

  Future<Result<Dua?>> call(String id) => _repository.getDuaById(id);
}
