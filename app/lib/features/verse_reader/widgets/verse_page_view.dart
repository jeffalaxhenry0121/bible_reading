import 'package:bible_reading_app/features/chapter_content/domain/entity/verse.dart';
import 'package:bible_reading_app/core/widgets/vocab_table.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class VersePageView extends StatelessWidget {
  const VersePageView({super.key, required this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'feature.reader.verseLabel'.tr(args: ['${verse.number}']),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            verse.english,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            verse.translationKo,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
          const SizedBox(height: 28),
          Text(
            'feature.reader.wordsTitle'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          VocabTable(entries: verse.vocabulary),
        ],
      ),
    );
  }
}
