import '../../../../core/utils/result.dart';
import '../entities/dua.dart';
import '../repositories/dua_repository.dart';

/// Retrieves the full collection of duas from the configured repository.
class GetAllDuas {
  const GetAllDuas(this._repository);

  final DuaRepository _repository;

  Future<Result<List<Dua>>> call() => _repository.getAllDuas();
}
