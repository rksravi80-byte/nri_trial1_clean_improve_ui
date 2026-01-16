import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nri_trial1_clean/features/storage/data/search_repository.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchRepository repository;
  Timer? _debounce;

  SearchCubit(this.repository) : super(const SearchState());

  void onQueryChanged(String query) {
    _debounce?.cancel();

    final q = query.trim().toLowerCase();

    if (q.isEmpty) {
      emit(const SearchState());
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      emit(state.copyWith(isSearching: true, isLoading: true));

      try {
        final results = await repository.searchUsers(q);
        emit(
          state.copyWith(
            isSearching: true,
            isLoading: false,
            results: results,
          ),
        );
      } catch (_) {
        emit(state.copyWith(isLoading: false));
      }
    });
  }

  // ==========================
  // 🕒 RECENT SEARCH HISTORY
  // ==========================
  void addToHistory(String query) {
    if (query.trim().isEmpty) return;

    final currentHistory = List<String>.from(state.recentSearches);
    // Remove if exists to push to top
    currentHistory.remove(query);
    // Add to front
    currentHistory.insert(0, query);

    // Keep max 10
    if (currentHistory.length > 10) {
      currentHistory.removeLast();
    }

    emit(state.copyWith(recentSearches: currentHistory));
  }

  void removeHistory(String query) {
    final currentHistory = List<String>.from(state.recentSearches);
    currentHistory.remove(query);
    emit(state.copyWith(recentSearches: currentHistory));
  }

  void clearHistory() {
    emit(state.copyWith(recentSearches: []));
  }

  void clear() {
    _debounce?.cancel();
    // Don't clear history
    emit(state.copyWith(
      isSearching: false,
      isLoading: false,
      results: [],
      // Keep history
    ));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
