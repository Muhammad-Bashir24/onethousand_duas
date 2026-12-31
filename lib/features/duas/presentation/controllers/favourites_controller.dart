import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../providers/duas_providers.dart';

/// Manages the set of bookmarked/favourite dua IDs backed by [DuaRepository].
class FavouritesController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final result = await ref.read(duaRepositoryProvider).getFavouriteDuaIds();
    return switch (result) {
      Success(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  Future<void> toggle(String duaId) async {
    final repository = ref.read(duaRepositoryProvider);
    final result = await repository.toggleFavourite(duaId);
    if (result is Err) return;

    final refreshed = await repository.getFavouriteDuaIds();
    state = switch (refreshed) {
      Success(:final value) => AsyncData(value),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }
}

final favouritesControllerProvider =
    AsyncNotifierProvider<FavouritesController, Set<String>>(
  FavouritesController.new,
);
