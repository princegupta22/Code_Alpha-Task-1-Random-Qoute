import 'dart:math';
import '../models/quote_model.dart';
import '../services/quotes_service.dart';
import '../services/favorites_service.dart';
import '../../core/utils/sort_option.dart';
import 'quote_repository.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  QuoteRepositoryImpl({
    required QuotesService quotesService,
    required FavoritesService favoritesService,
  })  : _quotesService = quotesService,
        _favoritesService = favoritesService;

  final QuotesService _quotesService;
  final FavoritesService _favoritesService;
  final Random _random = Random();

  List<Quote>? _cachedQuotes;

  Future<List<Quote>> _getQuotes() async {
    _cachedQuotes ??= await _quotesService.loadQuotes();
    return _cachedQuotes!;
  }

  @override
  Future<List<Quote>> getAllQuotes() => _getQuotes();

  @override
  Future<Quote> getRandomQuote({int? excludeId}) async {
    final quotes = await _getQuotes();
    final filtered = excludeId != null ? quotes.where((q) => q.id != excludeId).toList() : quotes;
    return filtered[_random.nextInt(filtered.length)];
  }

  @override
  Future<List<Quote>> getFavorites() => _favoritesService.loadFavorites();

  @override
  Future<void> toggleFavorite(Quote quote) async {
    final favorites = await _favoritesService.loadFavorites();
    final exists = favorites.any((q) => q.id == quote.id);
    if (exists) {
      favorites.removeWhere((q) => q.id == quote.id);
    } else {
      favorites.add(quote);
    }
    await _favoritesService.saveFavorites(favorites);
  }

  @override
  Future<bool> isFavorite(int quoteId) async {
    final favorites = await _favoritesService.loadFavorites();
    return favorites.any((q) => q.id == quoteId);
  }

  @override
  Future<List<Quote>> searchFavorites(String query) async {
    final favorites = await _favoritesService.loadFavorites();
    if (query.trim().isEmpty) return favorites;
    final lower = query.toLowerCase();
    return favorites
        .where((q) =>
            q.text.toLowerCase().contains(lower) ||
            q.author.toLowerCase().contains(lower) ||
            q.category.toLowerCase().contains(lower))
        .toList();
  }

  @override
  Future<List<Quote>> sortFavorites(List<Quote> favorites, SortOption option) async {
    final sorted = List<Quote>.from(favorites);
    switch (option) {
      case SortOption.newest:
        sorted.sort((a, b) => b.id.compareTo(a.id));
      case SortOption.author:
        sorted.sort((a, b) => a.author.compareTo(b.author));
      case SortOption.category:
        sorted.sort((a, b) => a.category.compareTo(b.category));
      case SortOption.alphabetical:
        sorted.sort((a, b) => a.text.compareTo(b.text));
    }
    return sorted;
  }
}
