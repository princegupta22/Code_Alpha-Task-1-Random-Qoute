import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/quote_model.dart';
import '../core/utils/sort_option.dart';
import 'repository_provider.dart';

class FavoritesState {
  final List<Quote> favorites;
  final List<Quote> filtered;
  final String searchQuery;
  final SortOption sortOption;
  final bool isLoading;

  const FavoritesState({
    this.favorites = const [],
    this.filtered = const [],
    this.searchQuery = '',
    this.sortOption = SortOption.newest,
    this.isLoading = false,
  });

  FavoritesState copyWith({
    List<Quote>? favorites,
    List<Quote>? filtered,
    String? searchQuery,
    SortOption? sortOption,
    bool? isLoading,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      filtered: filtered ?? this.filtered,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool isFavorite(int quoteId) => favorites.any((q) => q.id == quoteId);
}

class FavoritesNotifier extends Notifier<FavoritesState> {
  @override
  FavoritesState build() {
    Future.microtask(() => _load());
    return const FavoritesState(isLoading: true);
  }

  Future<void> _load() async {
    final repo = ref.read(quoteRepositoryProvider);
    final favs = await repo.getFavorites();
    final sorted = await repo.sortFavorites(favs, SortOption.newest);
    state = FavoritesState(
      favorites: sorted,
      filtered: sorted,
      isLoading: false,
    );
  }

  Future<bool> toggleFavorite(Quote quote) async {
    final repo = ref.read(quoteRepositoryProvider);
    await repo.toggleFavorite(quote);
    final favs = await repo.getFavorites();
    final sorted = await repo.sortFavorites(favs, state.sortOption);
    final filtered = state.searchQuery.isEmpty
        ? sorted
        : await repo.searchFavorites(state.searchQuery);
    state = state.copyWith(favorites: sorted, filtered: filtered);
    return favs.any((q) => q.id == quote.id);
  }

  Future<void> search(String query) async {
    final repo = ref.read(quoteRepositoryProvider);
    if (query.isEmpty) {
      final sorted = await repo.sortFavorites(state.favorites, state.sortOption);
      state = state.copyWith(searchQuery: query, filtered: sorted);
      return;
    }
    final results = state.favorites
        .where((q) =>
            q.text.toLowerCase().contains(query.toLowerCase()) ||
            q.author.toLowerCase().contains(query.toLowerCase()) ||
            q.category.toLowerCase().contains(query.toLowerCase()))
        .toList();
    state = state.copyWith(searchQuery: query, filtered: results);
  }

  Future<void> sort(SortOption option) async {
    final repo = ref.read(quoteRepositoryProvider);
    final sorted = await repo.sortFavorites(state.favorites, option);
    final filtered = state.searchQuery.isEmpty
        ? sorted
        : await repo.searchFavorites(state.searchQuery);
    state = state.copyWith(sortOption: option, favorites: sorted, filtered: filtered);
  }

  Future<void> refresh() => _load();
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, FavoritesState>(FavoritesNotifier.new);
