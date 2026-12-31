import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds UI interaction state for the swipeable dua deck on Home.
class DeckState {
  const DeckState({
    this.currentIndex = 0,
    this.selectedCategory = allCategories,
  });

  static const String allCategories = 'All Duas';

  final int currentIndex;
  final String selectedCategory;

  DeckState copyWith({
    int? currentIndex,
    String? selectedCategory,
  }) {
    return DeckState(
      currentIndex: currentIndex ?? this.currentIndex,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class DeckController extends Notifier<DeckState> {
  @override
  DeckState build() => const DeckState();

  void selectCategory(String category) {
    state = DeckState(currentIndex: 0, selectedCategory: category);
  }

  void next(int deckLength) {
    if (deckLength == 0) return;
    state = state.copyWith(currentIndex: state.currentIndex + 1);
  }

  void previous() {
    if (state.currentIndex <= 0) return;
    state = state.copyWith(currentIndex: state.currentIndex - 1);
  }

  void reset() {
    state = state.copyWith(currentIndex: 0);
  }

  void jumpToIndex(int index) {
    state = state.copyWith(currentIndex: index < 0 ? 0 : index);
  }
}

final deckControllerProvider = NotifierProvider<DeckController, DeckState>(
  DeckController.new,
);
