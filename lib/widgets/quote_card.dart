import 'package:flutter/material.dart';
import '../data/models/quote_model.dart';
import '../core/extensions/context_extensions.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_colors.dart';
import 'category_chip.dart';

class QuoteCard extends StatelessWidget {
  final Quote quote;
  final int currentIndex;
  final int totalQuotes;

  const QuoteCard({
    super.key,
    required this.quote,
    required this.currentIndex,
    required this.totalQuotes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: context.isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(76),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: context.primaryColor.withAlpha(18),
                  blurRadius: 40,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CategoryChip(label: quote.category),
                Text(
                  'Quote $currentIndex / $totalQuotes',
                  style: AppTextStyles.quoteCounter(context.subtextColor),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [context.primaryColor, context.accentColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: Icon(
                Icons.format_quote_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              quote.text,
              style: AppTextStyles.quoteText(context.textColor),
            ),
            const SizedBox(height: 28),
            const Divider(height: 1),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 3,
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [context.primaryColor, context.accentColor],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '— ${quote.author}',
                  style: AppTextStyles.authorText(context.subtextColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class QuoteCardCompact extends StatelessWidget {
  final Quote quote;
  final VoidCallback? onDelete;

  const QuoteCardCompact({
    super.key,
    required this.quote,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(context.isDark ? 51 : 10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CategoryChip(label: quote.category),
                ),
                if (onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.heartRed.withAlpha(26),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: AppColors.heartRed,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '"${quote.text}"',
              style: AppTextStyles.bodyLarge(context.textColor),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Text(
              '— ${quote.author}',
              style: AppTextStyles.authorText(context.subtextColor),
            ),
          ],
        ),
      ),
    );
  }
}
