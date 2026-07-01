import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/quote_model.dart';
import 'repository_provider.dart';

class QuoteState {
  final Quote? currentQuote;
  final List<Quote> allQuotes;
  final bool isLoading;
  final bool isAnimating;

  const QuoteState({
    this.currentQuote,
    this.allQuotes = const [],
    this.isLoading = false,
    this.isAnimating = false,
  });

  QuoteState copyWith({
    Quote? currentQuote,
    List<Quote>? allQuotes,
    bool? isLoading,
    bool? isAnimating,
  }) {
    return QuoteState(
      currentQuote: currentQuote ?? this.currentQuote,
      allQuotes: allQuotes ?? this.allQuotes,
      isLoading: isLoading ?? this.isLoading,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }

  int get currentIndex {
    if (currentQuote == null || allQuotes.isEmpty) return 0;
    return allQuotes.indexWhere((q) => q.id == currentQuote!.id) + 1;
  }

  int get totalQuotes => allQuotes.length;
}

class QuoteNotifier extends Notifier<QuoteState> {
  @override
  QuoteState build() {
    Future.microtask(() => _initialize());
    return const QuoteState(isLoading: true);
  }

  Future<void> _initialize() async {
    final repo = ref.read(quoteRepositoryProvider);
    final quotes = await repo.getAllQuotes();
    final first = await repo.getRandomQuote();
    state = QuoteState(
      currentQuote: first,
      allQuotes: quotes,
      isLoading: false,
    );
  }

  Future<void> nextQuote() async {
    if (state.isAnimating) return;
    state = state.copyWith(isAnimating: true);

    final repo = ref.read(quoteRepositoryProvider);
    final next = await repo.getRandomQuote(excludeId: state.currentQuote?.id);

    state = state.copyWith(
      currentQuote: next,
      isAnimating: false,
    );
  }
}

final quoteProvider = NotifierProvider<QuoteNotifier, QuoteState>(QuoteNotifier.new);
