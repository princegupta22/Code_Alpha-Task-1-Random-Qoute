import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/quote_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/quote_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/theme_toggle.dart';
import '../../widgets/empty_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quoteState = ref.watch(quoteProvider);
    final favState = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(context: context, ref: ref),
            Expanded(
              child: quoteState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : quoteState.currentQuote == null
                      ? const EmptyState(
                          icon: Icons.format_quote_rounded,
                          title: 'No Quotes Found',
                          subtitle: 'Something went wrong loading quotes.',
                        )
                      : _QuoteBody(
                          quoteState: quoteState,
                          favState: favState,
                          ref: ref,
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar({required this.context, required this.ref});

  final BuildContext context;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.horizontalPadding,
        vertical: 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: AppTextStyles.appBarTitle(context.textColor),
              ),
              Text(
                AppConstants.appSubtitle,
                style: AppTextStyles.appBarSubtitle(context.subtextColor),
              ),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.favorites),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.borderColor, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(13),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite_border_rounded,
                    color: context.primaryColor,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const ThemeToggle(),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuoteBody extends ConsumerStatefulWidget {
  final QuoteState quoteState;
  final FavoritesState favState;
  final WidgetRef ref;

  const _QuoteBody({
    required this.quoteState,
    required this.favState,
    required this.ref,
  });

  @override
  ConsumerState<_QuoteBody> createState() => _QuoteBodyState();
}

class _QuoteBodyState extends ConsumerState<_QuoteBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cardController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  int? _prevQuoteId;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(
      vsync: this,
      duration: AppConstants.animationDuration,
    );
    _cardFade = CurvedAnimation(parent: _cardController, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic));
    _cardController.forward();
  }

  @override
  void didUpdateWidget(covariant _QuoteBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newId = widget.quoteState.currentQuote?.id;
    if (newId != _prevQuoteId) {
      _prevQuoteId = newId;
      _cardController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quoteState.currentQuote!;
    final isFav = widget.favState.isFavorite(quote.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.horizontalPadding,
        vertical: 8,
      ),
      child: Column(
        children: [
          FadeTransition(
            opacity: _cardFade,
            child: SlideTransition(
              position: _cardSlide,
              child: QuoteCard(
                quote: quote,
                currentIndex: widget.quoteState.currentIndex,
                totalQuotes: widget.quoteState.totalQuotes,
              ),
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'New Quote',
            icon: Icons.shuffle_rounded,
            onPressed: () => ref.read(quoteProvider.notifier).nextQuote(),
            isLoading: widget.quoteState.isAnimating,
          ),
          const SizedBox(height: 14),
          FavoriteButton(
            isFavorite: isFav,
            onTap: () async {
              final added =
                  await ref.read(favoritesProvider.notifier).toggleFavorite(quote);
              if (context.mounted) {
                context.showSnack(
                  added ? 'Added to favorites' : 'Removed from favorites',
                );
              }
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
