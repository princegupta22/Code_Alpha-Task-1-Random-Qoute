import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/quotes_service.dart';
import '../data/services/favorites_service.dart';
import '../data/repositories/quote_repository.dart';
import '../data/repositories/quote_repository_impl.dart';

final quotesServiceProvider = Provider<QuotesService>((ref) => QuotesService());

final favoritesServiceProvider = Provider<FavoritesService>((ref) => FavoritesService());

final quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  return QuoteRepositoryImpl(
    quotesService: ref.read(quotesServiceProvider),
    favoritesService: ref.read(favoritesServiceProvider),
  );
});
