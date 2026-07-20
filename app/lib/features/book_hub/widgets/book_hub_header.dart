import 'package:bible_reading_app/features/book_journey/domain/entity/journey_book.dart';
import 'package:flutter/material.dart';

class BookHubHeader extends StatelessWidget {
  const BookHubHeader({super.key, required this.book});

  final JourneyBook book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          book.englishName,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          book.koreanName,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }
}
