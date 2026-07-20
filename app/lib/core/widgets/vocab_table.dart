import 'package:bible_reading_app/features/chapter_content/domain/entity/vocab_entry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class VocabTable extends StatelessWidget {
  const VocabTable({super.key, required this.entries});

  final List<VocabEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Text(
        'feature.reader.noNewWords'.tr(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
            ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    entry.english,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(entry.meaningKo),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
