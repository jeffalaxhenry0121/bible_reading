import 'package:bible_reading_app/core/widgets/vocab_table.dart';
import 'package:bible_reading_app/features/chapter_content/domain/entity/story_unit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class StoryPageView extends StatelessWidget {
  const StoryPageView({super.key, required this.story});

  final StoryUnit story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            story.titleKo,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (story.titleEn.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              story.titleEn,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              story.summaryKo,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (story.narrativeEn != null && story.narrativeEn!.isNotEmpty) ...[
            Text(
              story.narrativeEn!,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            story.narrativeKo,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.65),
          ),
          const SizedBox(height: 28),
          Text(
            'feature.reader.wordsTitle'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          VocabTable(entries: story.vocabulary),
        ],
      ),
    );
  }
}
