import '../models/quote_model.dart';
import '../../core/utils/sort_option.dart';

abstract class QuoteRepository {
  Future<List<Quote>> getAllQuotes();
  Future<Quote> getRandomQuote({int? excludeId});
  Future<List<Quote>> getFavorites();
  Future<void> toggleFavorite(Quote quote);
  Future<List<Quote>> searchFavorites(String query);
  Future<List<Quote>> sortFavorites(List<Quote> favorites, SortOption option);
  Future<bool> isFavorite(int quoteId);
}
