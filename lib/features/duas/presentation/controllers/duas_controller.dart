import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/dua.dart';
import '../providers/duas_providers.dart';

/// Manages loading and querying the dua collection for the presentation layer.
class DuasController extends AsyncNotifier<List<Dua>> {
  @override
  Future<List<Dua>> build() => _fetchAllDuas();

  /// Reloads the full dua collection.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchAllDuas);
  }

  /// Filters the dua collection using [query].
  Future<void> search(String query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(searchDuasUseCaseProvider)(query);
      return switch (result) {
        Success(:final value) => value,
        Err(:final failure) => throw failure,
      };
    });
  }

  Future<List<Dua>> _fetchAllDuas() async {
    final result = await ref.read(getAllDuasUseCaseProvider)();
    return switch (result) {
      Success(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }
}

final duasControllerProvider = AsyncNotifierProvider<DuasController, List<Dua>>(
  DuasController.new,
);
