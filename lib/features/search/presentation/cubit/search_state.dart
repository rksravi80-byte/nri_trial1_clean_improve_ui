class SearchState {
  final bool isSearching;
  final bool isLoading;
  final List<Map<String, dynamic>> results;
  final List<String> recentSearches;

  const SearchState({
    this.isSearching = false,
    this.isLoading = false,
    this.results = const [],
    this.recentSearches = const [],
  });

  SearchState copyWith({
    bool? isSearching,
    bool? isLoading,
    List<Map<String, dynamic>>? results,
    List<String>? recentSearches,
  }) {
    return SearchState(
      isSearching: isSearching ?? this.isSearching,
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}
