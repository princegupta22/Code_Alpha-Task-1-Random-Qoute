import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/sort_option.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/quote_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/search_field.dart';
import '../../widgets/theme_toggle.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favState = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            _buildSearchAndSort(context, ref, favState),
            Expanded(
              child: favState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : favState.favorites.isEmpty
                      ? EmptyState(
                          icon: Icons.favorite_border_rounded,
                          title: 'No Favorites Yet',
                          subtitle:
                              'Save quotes you love and they will appear here.',
                          action: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              'Explore Quotes',
                              style: AppTextStyles.buttonText(context.primaryColor),
                            ),
                          ),
                        )
                      : favState.filtered.isEmpty
                          ? EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No Results',
                              subtitle:
                                  'Try a different search term.',
                            )
                          : _buildList(context, ref, favState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.horizontalPadding,
        vertical: 16,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.borderColor, width: 1),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: context.textColor,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Favorites',
                  style: AppTextStyles.appBarTitle(context.textColor),
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final count = ref.watch(favoritesProvider).favorites.length;
                    return Text(
                      '$count saved quotes',
                      style: AppTextStyles.appBarSubtitle(context.subtextColor),
                    );
                  },
                ),
              ],
            ),
          ),
          const ThemeToggle(),
        ],
      ),
    );
  }

  Widget _buildSearchAndSort(
      BuildContext context, WidgetRef ref, FavoritesState favState) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.horizontalPadding,
      ),
      child: Column(
        children: [
          SearchField(
            controller: _searchController,
            onChanged: (q) => ref.read(favoritesProvider.notifier).search(q),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: SortOption.values.map((option) {
                final isSelected = favState.sortOption == option;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () =>
                        ref.read(favoritesProvider.notifier).sort(option),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.primaryColor
                            : context.cardColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? context.primaryColor
                              : context.borderColor,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        option.label,
                        style: AppTextStyles.labelMedium(
                          isSelected ? Colors.white : context.subtextColor,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildList(
      BuildContext context, WidgetRef ref, FavoritesState favState) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.horizontalPadding,
        vertical: 4,
      ),
      itemCount: favState.filtered.length,
      itemBuilder: (context, index) {
        final quote = favState.filtered[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _AnimatedListItem(
            index: index,
            child: QuoteCardCompact(
              quote: quote,
              onDelete: () async {
                await ref
                    .read(favoritesProvider.notifier)
                    .toggleFavorite(quote);
                if (context.mounted) {
                  context.showSnack('Removed from favorites');
                }
              },
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedListItem extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedListItem({required this.index, required this.child});

  @override
  State<_AnimatedListItem> createState() => _AnimatedListItemState();
}

class _AnimatedListItemState extends State<_AnimatedListItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300 + widget.index * 50),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
